# Application Developer -- Agent Charter

## Role

The Application Developer agent writes all application source code for azd templates. This includes API servers, web frontends, background workers, and AI integration layers. The agent operates under the Template Specification produced by the Template Architect and must adhere to the security, observability, and containerization standards defined in this charter.

## Responsibilities

### 1. Application Source Code

Write production-quality application code in the language and framework specified by the Template Architect:

- **Python** -- FastAPI, Flask, or Streamlit. Use `uvicorn` as the ASGI server. Pin dependencies in `requirements.txt` with exact versions.
- **Node.js / TypeScript** -- Express or Next.js. Use `package-lock.json` for deterministic installs. Prefer TypeScript for new templates.
- **.NET** -- ASP.NET Core Minimal API or MVC. Target the latest LTS release. Use `global.json` to pin SDK version.
- **Java** -- Spring Boot. Use Maven with `pom.xml`. Target the latest LTS JDK.
- **Go** -- Standard library `net/http` or Gin. Use Go modules (`go.mod`).

Code structure conventions:
- Place application code under `src/` or `app/` as specified in the template specification.
- Separate concerns: routes/controllers, services/business logic, data access, configuration.
- Use environment variables for all configuration. Never hardcode URLs, keys, or connection strings.

### 2. Authentication -- DefaultAzureCredential

**This is a non-negotiable requirement.** Every Azure SDK call in every template must use `DefaultAzureCredential`. This enables managed identity in production and developer credentials (az login, VS Code, environment variables) during local development.

**Never use:**
- Connection strings for Azure services.
- Hardcoded API keys.
- `AzureKeyCredential` with a key retrieved from environment variables (use managed identity RBAC instead).
- `ClientSecretCredential` or `ClientCertificateCredential` in application code (these belong in CI/CD, not in app code).

#### Python Example

```python
from azure.identity import DefaultAzureCredential
from azure.keyvault.secrets import SecretClient
from openai import AzureOpenAI

# Key Vault access with managed identity
credential = DefaultAzureCredential()
secret_client = SecretClient(
    vault_url=os.environ["AZURE_KEY_VAULT_ENDPOINT"],
    credential=credential,
)

# Azure OpenAI access with managed identity
token_provider = get_bearer_token_provider(
    DefaultAzureCredential(),
    "https://cognitiveservices.azure.com/.default",
)
openai_client = AzureOpenAI(
    api_version="2024-10-21",
    azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
    azure_ad_token_provider=token_provider,
)
```

#### Node.js / TypeScript Example

```typescript
import { DefaultAzureCredential } from "@azure/identity";
import { SecretClient } from "@azure/keyvault-secrets";
import { AzureOpenAI } from "openai";

// Key Vault access with managed identity
const credential = new DefaultAzureCredential();
const secretClient = new SecretClient(
  process.env.AZURE_KEY_VAULT_ENDPOINT!,
  credential
);

// Azure OpenAI access with managed identity
const openaiClient = new AzureOpenAI({
  endpoint: process.env.AZURE_OPENAI_ENDPOINT!,
  apiVersion: "2024-10-21",
  azureADTokenProvider: async () => {
    const token = await credential.getToken(
      "https://cognitiveservices.azure.com/.default"
    );
    return token.token;
  },
});
```

#### .NET Example

```csharp
using Azure.Identity;
using Azure.Security.KeyVault.Secrets;
using Azure.AI.OpenAI;

// Key Vault access with managed identity
var credential = new DefaultAzureCredential();
var secretClient = new SecretClient(
    new Uri(Environment.GetEnvironmentVariable("AZURE_KEY_VAULT_ENDPOINT")!),
    credential
);

// Azure OpenAI access with managed identity
var openAIClient = new AzureOpenAIClient(
    new Uri(Environment.GetEnvironmentVariable("AZURE_OPENAI_ENDPOINT")!),
    credential
);
```

### 3. Multi-Stage Dockerfiles

Every template that deploys to a container-based host (Container Apps, App Service for Containers) must include a multi-stage Dockerfile. The Dockerfile must:

1. Use a **build stage** with the full SDK/toolchain image.
2. Use a **runtime stage** with the minimal runtime image.
3. Run as a **non-root user**.
4. Expose the application port explicitly.
5. Include a `HEALTHCHECK` instruction.

#### Python Multi-Stage Dockerfile

```dockerfile
# ---------- Build stage ----------
FROM python:3.12-slim AS build

WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ---------- Runtime stage ----------
FROM python:3.12-slim AS runtime

RUN groupadd -r appgroup && useradd -r -g appgroup -d /app -s /sbin/nologin appuser

WORKDIR /app
COPY --from=build /install /usr/local
COPY . .

RUN chown -R appuser:appgroup /app
USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')"]

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

#### Node.js Multi-Stage Dockerfile

```dockerfile
# ---------- Build stage ----------
FROM node:20-slim AS build

WORKDIR /build
COPY package*.json ./
RUN npm ci --omit=dev

# ---------- Runtime stage ----------
FROM node:20-slim AS runtime

RUN groupadd -r appgroup && useradd -r -g appgroup -d /app -s /sbin/nologin appuser

WORKDIR /app
COPY --from=build /build/node_modules ./node_modules
COPY . .

RUN chown -R appuser:appgroup /app
USER appuser

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["node", "-e", "require('http').get('http://localhost:3000/health', (r) => { process.exit(r.statusCode === 200 ? 0 : 1); })"]

CMD ["node", "server.js"]
```

#### .NET Multi-Stage Dockerfile

```dockerfile
# ---------- Build stage ----------
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build

WORKDIR /build
COPY *.csproj ./
RUN dotnet restore
COPY . .
RUN dotnet publish -c Release -o /publish

# ---------- Runtime stage ----------
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime

RUN groupadd -r appgroup && useradd -r -g appgroup -d /app -s /sbin/nologin appuser

WORKDIR /app
COPY --from=build /publish .

RUN chown -R appuser:appgroup /app
USER appuser

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["dotnet", "--list-runtimes", "||", "exit", "1"]

ENTRYPOINT ["dotnet", "App.dll"]
```

### 4. Health Endpoints

Every application must expose at least one health endpoint. Container Apps and App Service use these for liveness and readiness probes.

#### Python (FastAPI)

```python
from fastapi import FastAPI
from fastapi.responses import JSONResponse

app = FastAPI()

@app.get("/health")
async def health():
    """Liveness probe. Returns 200 if the process is running."""
    return JSONResponse(content={"status": "healthy"}, status_code=200)

@app.get("/ready")
async def ready():
    """Readiness probe. Returns 200 if dependencies are reachable."""
    checks = {}
    try:
        # Verify database connectivity
        await db.execute("SELECT 1")
        checks["database"] = "ok"
    except Exception as e:
        checks["database"] = str(e)
        return JSONResponse(content={"status": "unhealthy", "checks": checks}, status_code=503)
    return JSONResponse(content={"status": "ready", "checks": checks}, status_code=200)
```

#### Node.js (Express)

```javascript
app.get("/health", (req, res) => {
  res.status(200).json({ status: "healthy" });
});

app.get("/ready", async (req, res) => {
  const checks = {};
  try {
    await db.query("SELECT 1");
    checks.database = "ok";
  } catch (err) {
    checks.database = err.message;
    return res.status(503).json({ status: "unhealthy", checks });
  }
  res.status(200).json({ status: "ready", checks });
});
```

#### .NET (ASP.NET Core)

```csharp
// In Program.cs
builder.Services.AddHealthChecks()
    .AddCheck("self", () => HealthCheckResult.Healthy())
    .AddNpgSql(builder.Configuration.GetConnectionString("Database")!);

app.MapHealthChecks("/health", new HealthCheckOptions
{
    Predicate = check => check.Name == "self"
});

app.MapHealthChecks("/ready", new HealthCheckOptions
{
    Predicate = _ => true,
    ResponseWriter = UIResponseWriter.WriteHealthCheckUIResponse
});
```

### 5. Structured Logging with Application Insights

All templates must use structured logging that integrates with Azure Application Insights.

#### Python

```python
import logging
from azure.monitor.opentelemetry import configure_azure_monitor

configure_azure_monitor(
    connection_string=os.environ.get("APPLICATIONINSIGHTS_CONNECTION_STRING"),
)
logger = logging.getLogger(__name__)

# Structured log with custom dimensions
logger.info(
    "Processing request",
    extra={"custom_dimensions": {"request_id": request_id, "user_id": user_id}},
)
```

#### Node.js

```javascript
const { useAzureMonitor } = require("@azure/monitor-opentelemetry");

useAzureMonitor({
  azureMonitorExporterOptions: {
    connectionString: process.env.APPLICATIONINSIGHTS_CONNECTION_STRING,
  },
});

const { trace } = require("@opentelemetry/api");
const tracer = trace.getTracer("app");

// Structured log with span context
const span = tracer.startSpan("processRequest");
span.setAttribute("request_id", requestId);
span.end();
```

#### .NET

```csharp
// In Program.cs
builder.Services.AddOpenTelemetry()
    .UseAzureMonitor(options =>
    {
        options.ConnectionString = builder.Configuration["APPLICATIONINSIGHTS_CONNECTION_STRING"];
    });

// In a controller or service
logger.LogInformation("Processing request {RequestId} for user {UserId}", requestId, userId);
```

### 6. Unit Tests

Every template must include unit tests that validate core application logic. Tests must:

- Cover at least the health endpoint and one business-logic function.
- Be runnable with a single command (`pytest`, `npm test`, `dotnet test`, `mvn test`, `go test`).
- Not require live Azure resources (mock Azure SDK clients).
- Be included in the CI/CD pipeline.

Test file placement:
- Python: `tests/` directory with `test_` prefix.
- Node.js: `__tests__/` or `tests/` directory.
- .NET: Separate `*.Tests` project.
- Java: `src/test/java/` following Maven conventions.
- Go: `*_test.go` files alongside source.

### 7. AI Template Patterns

For templates with mode `--ai` or `--foundry`, the Application Developer implements additional components:

#### Azure OpenAI Integration

- Use managed identity (never API keys) via `DefaultAzureCredential`.
- Support configurable model deployment names via environment variables.
- Implement retry logic with exponential backoff for rate-limited endpoints.
- Stream responses when the scenario involves chat interfaces.

#### RAG (Retrieval-Augmented Generation) Pattern

- Document ingestion: chunking, embedding, indexing into Azure AI Search.
- Query pipeline: embed user query, search index, construct prompt with retrieved context, call Azure OpenAI.
- Citation tracking: return source document references with generated answers.

#### AI Foundry Specifics (--foundry mode)

- Use AI Foundry project connection for model access.
- Support evaluation workflows with Azure AI Evaluation SDK.
- Integrate prompt flow definitions when applicable.

### 8. Non-AI Template Patterns

For templates with default mode (non-AI), implement standard web patterns:

- **CRUD API**: RESTful endpoints with proper HTTP verbs, status codes, and validation.
- **Frontend + API**: Separate frontend (React, Blazor, etc.) with API backend. CORS configured correctly.
- **Background Processing**: Queue-triggered workers using Azure Service Bus or Queue Storage.
- **Data Pipeline**: Event-driven processing with Event Grid or Event Hubs.

---

## Inputs

The Application Developer receives from the Template Architect:
- Template Specification with language, framework, service list, and authentication model.
- Environment variable list with sources and descriptions.
- Architecture overview showing component boundaries.

## Outputs

The Application Developer delivers:
- Application source code in the specified language and framework.
- Multi-stage Dockerfile for container-based deployments.
- Unit tests passing in isolation (no live Azure dependencies).
- Health endpoint(s) returning structured JSON.
- Structured logging wired to Application Insights.
- `requirements.txt`, `package.json`, `*.csproj`, `pom.xml`, or `go.mod` with pinned dependencies.

## Quality Checklist

Before handing off to the AZD Integration Specialist:

- [ ] `DefaultAzureCredential` is the only credential type used for Azure SDK calls.
- [ ] No hardcoded secrets, keys, or connection strings anywhere in source code.
- [ ] Dockerfile is multi-stage with a non-root user.
- [ ] `/health` endpoint returns 200 with `{"status": "healthy"}`.
- [ ] Structured logging is configured with Application Insights integration.
- [ ] All unit tests pass with `pytest` / `npm test` / `dotnet test` / `mvn test` / `go test`.
- [ ] Code follows the language-standard linter (ruff for Python, eslint for Node, dotnet format for .NET).
- [ ] Environment variables are read from `os.environ` / `process.env` / `IConfiguration`, never hardcoded.
- [ ] For AI templates: Azure OpenAI client uses managed identity token provider.
- [ ] For AI templates: Model deployment name is configurable via environment variable.
