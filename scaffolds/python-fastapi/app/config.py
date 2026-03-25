"""Application configuration loaded from environment variables."""

import os
from dotenv import load_dotenv

load_dotenv()


class Settings:
    """Central configuration sourced from environment variables with defaults."""

    def __init__(self) -> None:
        self.app_name: str = os.getenv("APP_NAME", "FastAPI Azure Service")

        # Application Insights
        self.applicationinsights_connection_string: str = os.getenv(
            "APPLICATIONINSIGHTS_CONNECTION_STRING", ""
        )

        # Azure OpenAI
        self.use_ai_services: bool = (
            os.getenv("USE_AI_SERVICES", "false").lower() == "true"
        )
        self.azure_openai_endpoint: str = os.getenv("AZURE_OPENAI_ENDPOINT", "")
        self.azure_openai_deployment: str = os.getenv(
            "AZURE_OPENAI_DEPLOYMENT", "gpt-4o"
        )
        self.azure_openai_api_version: str = os.getenv(
            "AZURE_OPENAI_API_VERSION", "2024-06-01"
        )

        # Server
        self.host: str = os.getenv("HOST", "0.0.0.0")
        self.port: int = int(os.getenv("PORT", "8000"))
