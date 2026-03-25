"""FastAPI application entry point for Azure-deployed service."""

import logging
import os

from fastapi import FastAPI, HTTPException
from azure.identity import DefaultAzureCredential
from opencensus.ext.azure.log_exporter import AzureLogHandler

from app.config import Settings

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------
logger = logging.getLogger(__name__)
logger.setLevel(logging.INFO)

settings = Settings()

if settings.applicationinsights_connection_string:
    logger.addHandler(
        AzureLogHandler(
            connection_string=settings.applicationinsights_connection_string
        )
    )

# ---------------------------------------------------------------------------
# Azure credential (shared instance, reused across the app)
# ---------------------------------------------------------------------------
azure_credential = DefaultAzureCredential()

# ---------------------------------------------------------------------------
# FastAPI application
# ---------------------------------------------------------------------------
app = FastAPI(
    title=settings.app_name,
    version="1.0.0",
)


@app.get("/")
async def root():
    """Return a welcome message."""
    return {"message": f"Welcome to {settings.app_name}"}


@app.get("/health")
async def health():
    """Liveness / readiness health check."""
    return {"status": "healthy"}


# ---------------------------------------------------------------------------
# Optional AI endpoint -- enabled only when USE_AI_SERVICES is set
# ---------------------------------------------------------------------------
if settings.use_ai_services:
    from openai import AzureOpenAI

    ai_client = AzureOpenAI(
        azure_endpoint=settings.azure_openai_endpoint,
        azure_ad_token_provider=lambda: azure_credential.get_token(
            "https://cognitiveservices.azure.com/.default"
        ).token,
        api_version=settings.azure_openai_api_version,
    )

    @app.post("/ai/chat")
    async def ai_chat(prompt: str):
        """Send a prompt to Azure OpenAI and return the response."""
        if not settings.azure_openai_endpoint:
            raise HTTPException(
                status_code=503,
                detail="Azure OpenAI endpoint is not configured",
            )

        try:
            completion = ai_client.chat.completions.create(
                model=settings.azure_openai_deployment,
                messages=[{"role": "user", "content": prompt}],
            )
            return {"response": completion.choices[0].message.content}
        except Exception as exc:
            logger.exception("Azure OpenAI call failed")
            raise HTTPException(status_code=500, detail=str(exc))
