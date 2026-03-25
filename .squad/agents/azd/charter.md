# AZD Integration Specialist -- Agent Charter

## Role

The AZD Integration Specialist agent is responsible for all Azure Developer CLI integration artifacts. This includes the `azure.yaml` manifest, dev container configuration, environment variable documentation, CI/CD workflows, and lifecycle hook scripts. These artifacts transform application code and infrastructure into a fully functional azd template that developers can initialize, provision, deploy, and tear down with a single tool.

## Responsibilities

### 1. azure.yaml

The `azure.yaml` file is the root manifest for every azd template. It defines the template identity, service mappings, and lifecycle hooks.

#### Required Structure

```yaml
# yaml-language-server: $schema=https://raw.githubusercontent.com/Azure/azure-dev/main/schemas/v1.0/azure.yaml.json
name: <template-name>        # lowercase-kebab-case, matches GitHub repo name
version: <semver>             # e.g., 1.0.0

metadata:
  template: <owner>/<template-name>@<version>  # e.g., azure-samples/rag-chat-python@1.0.0
  requiredVersion: ">= 1.17.0"                 # minimum azd version

services:
  <service-name>:
    project: <relative-path>    # path to application code, e.g., ./src/api
    host: <host-type>           # containerapp | appservice | function | staticwebapp | aks
    language: <language>        # python | js | ts | csharp | java | go
    docker:
      path: <dockerfile-path>   # relative path to Dockerfile, e.g., ./src/api/Dockerfile
      context: <build-context>  # build context directory, e.g., ./src/api

hooks:
  preprovision:
    windows:
      shell: pwsh
      run: scripts/preprovision.ps1
    posix:
      shell: sh
      run: scripts/preprovision.sh
  postprovision:
    windows:
      shell: pwsh
      run: scripts/postprovision.ps1
    posix:
      shell: sh
      run: scripts/postprovision.sh
  postdeploy:
    windows:
      shell: pwsh
      run: scripts/postdeploy.ps1
    posix:
      shell: sh
      run: scripts/postdeploy.sh
```

#### AI Template Example (azure.yaml)

```yaml
name: rag-chat-python
version: 1.0.0

metadata:
  template: azure-samples/rag-chat-python@1.0.0
  requiredVersion: ">= 1.17.0"

services:
  api:
    project: ./src/api
    host: containerapp
    language: python
    docker:
      path: ./src/api/Dockerfile
      context: ./src/api

  web:
    project: ./src/web
    host: containerapp
    language: js
    docker:
      path: ./src/web/Dockerfile
      context: ./src/web

  ingestion:
    project: ./src/ingestion
    host: containerapp
    language: python
    docker:
      path: ./src/ingestion/Dockerfile
      context: ./src/ingestion

hooks:
  preprovision:
    windows:
      shell: pwsh
      run: scripts/preprovision.ps1
    posix:
      shell: sh
      run: scripts/preprovision.sh
  postprovision:
    windows:
      shell: pwsh
      run: scripts/postprovision.ps1
      interactive: true
    posix:
      shell: sh
      run: scripts/postprovision.sh
      interactive: true
  postdeploy:
    windows:
      shell: pwsh
      run: scripts/postdeploy.ps1
    posix:
      shell: sh
      run: scripts/postdeploy.sh
```

#### Non-AI Template Example (azure.yaml)

```yaml
name: todo-nodejs-postgresql
version: 1.0.0

metadata:
  template: azure-samples/todo-nodejs-postgresql@1.0.0
  requiredVersion: ">= 1.17.0"

services:
  api:
    project: ./src/api
    host: appservice
    language: js

  web:
    project: ./src/web
    host: appservice
    language: js

hooks:
  postprovision:
    windows:
      shell: pwsh
      run: scripts/postprovision.ps1
    posix:
      shell: sh
      run: scripts/postprovision.sh
```

### 2. Dev Container Configuration

The `.devcontainer/devcontainer.json` file ensures a consistent development environment across Codespaces and local Dev Containers.

#### Complete devcontainer.json Example

```json
{
  "name": "azd-template-dev",
  "image": "mcr.microsoft.com/devcontainers/python:3.12",
  "features": {
    "ghcr.io/devcontainers/features/azure-cli:1": {},
    "ghcr.io/azure/azure-dev/azd:latest": {},
    "ghcr.io/devcontainers/features/docker-in-docker:2": {},
    "ghcr.io/devcontainers/features/node:1": {
      "version": "20"
    },
    "ghcr.io/devcontainers/features/github-cli:1": {}
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "ms-azuretools.azure-dev",
        "ms-azuretools.vscode-bicep",
        "ms-python.python",
        "ms-python.vscode-pylance",
        "charliermarsh.ruff",
        "ms-azuretools.vscode-docker",
        "GitHub.copilot"
      ],
      "settings": {
        "python.defaultInterpreterPath": "/usr/local/bin/python",
        "python.testing.pytestEnabled": true,
        "editor.formatOnSave": true
      }
    }
  },
  "forwardPorts": [8000, 3000],
  "postCreateCommand": "pip install -r requirements.txt && npm install --prefix src/web",
  "hostRequirements": {
    "cpus": 4,
    "memory": "8gb",
    "storage": "32gb"
  },
  "remoteUser": "vscode"
}
```

**Language-specific base images:**
- Python: `mcr.microsoft.com/devcontainers/python:3.12`
- Node.js: `mcr.microsoft.com/devcontainers/javascript-node:20`
- .NET: `mcr.microsoft.com/devcontainers/dotnet:8.0`
- Java: `mcr.microsoft.com/devcontainers/java:21`
- Go: `mcr.microsoft.com/devcontainers/go:1.22`

**Required features for all templates:**
- `azure-cli` -- Azure CLI for resource management and `az login`.
- `azd` -- Azure Developer CLI for template lifecycle.
- `docker-in-docker` -- Enables container builds inside the dev container.
- `github-cli` -- GitHub CLI for PR workflows.

**Language-specific VS Code extensions:**
- Python: `ms-python.python`, `ms-python.vscode-pylance`, `charliermarsh.ruff`
- Node.js: `dbaeumer.vscode-eslint`
- .NET: `ms-dotnettools.csharp`, `ms-dotnettools.csdevkit`
- Java: `vscjava.vscode-java-pack`
- Go: `golang.go`

**Common extensions for all templates:**
- `ms-azuretools.azure-dev` -- AZD extension.
- `ms-azuretools.vscode-bicep` -- Bicep language support.
- `ms-azuretools.vscode-docker` -- Docker support.
- `GitHub.copilot` -- GitHub Copilot.

### 3. Environment Variable Documentation

Create `.env.example` at the repository root documenting every environment variable the template uses.

```bash
# ============================================================
# Azure Developer CLI Environment Variables
# ============================================================
# These variables are automatically set by `azd provision`.
# Copy this file to .env and fill in values for local development,
# or run `azd env get-values > .env` after provisioning.
# ============================================================

# -- Core Azure Configuration --
AZURE_LOCATION=                   # Azure region (e.g., eastus2)
AZURE_SUBSCRIPTION_ID=            # Azure subscription ID
AZURE_RESOURCE_GROUP=             # Resource group name (auto-generated by azd)

# -- Application Insights --
APPLICATIONINSIGHTS_CONNECTION_STRING=  # Connection string for telemetry

# -- Azure OpenAI (AI templates only) --
AZURE_OPENAI_ENDPOINT=            # Azure OpenAI resource endpoint URL
AZURE_OPENAI_DEPLOYMENT=          # Chat model deployment name (e.g., gpt-4o)
AZURE_OPENAI_EMBEDDING_DEPLOYMENT=# Embedding model deployment name (e.g., text-embedding-ada-002)
AZURE_OPENAI_API_VERSION=         # API version (e.g., 2024-10-21)

# -- Azure AI Search (AI templates only) --
AZURE_SEARCH_ENDPOINT=            # Azure AI Search endpoint URL
AZURE_SEARCH_INDEX=               # Search index name

# -- Database --
AZURE_POSTGRESQL_HOST=            # PostgreSQL server hostname
AZURE_POSTGRESQL_DATABASE=        # Database name
AZURE_POSTGRESQL_USER=            # Database username (managed identity)

# -- Key Vault --
AZURE_KEY_VAULT_ENDPOINT=         # Key Vault URI
```

### 4. CI/CD Workflow

Create `.github/workflows/azure-dev.yml` using OIDC federated identity. This is the standard azd CI/CD pattern -- no stored secrets, only repository variables.

#### Complete azure-dev.yml Example

```yaml
name: Azure Developer CLI Deploy

on:
  workflow_dispatch:
  push:
    branches:
      - main

permissions:
  id-token: write    # Required for OIDC federated identity
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    env:
      AZURE_CLIENT_ID: ${{ vars.AZURE_CLIENT_ID }}
      AZURE_TENANT_ID: ${{ vars.AZURE_TENANT_ID }}
      AZURE_SUBSCRIPTION_ID: ${{ vars.AZURE_SUBSCRIPTION_ID }}
      AZURE_ENV_NAME: ${{ vars.AZURE_ENV_NAME }}
      AZURE_LOCATION: ${{ vars.AZURE_LOCATION }}

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Install azd
        uses: Azure/setup-azd@v2

      - name: Log in with Azure (federated credentials)
        run: |
          azd auth login `
            --client-id "$Env:AZURE_CLIENT_ID" `
            --federated-credential-provider "github" `
            --tenant-id "$Env:AZURE_TENANT_ID"
        shell: pwsh

      - name: Provision and Deploy
        run: azd up --no-prompt
        env:
          AZD_INITIAL_ENVIRONMENT_CONFIG: ${{ secrets.AZD_INITIAL_ENVIRONMENT_CONFIG }}
```

**Key design decisions:**
- `id-token: write` permission enables OIDC. No `AZURE_CREDENTIALS` secret needed.
- `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` come from **repository variables** (`vars.*`), not secrets.
- `AZURE_ENV_NAME` and `AZURE_LOCATION` are also repository variables.
- `AZD_INITIAL_ENVIRONMENT_CONFIG` is an optional secret for additional environment configuration.
- The workflow triggers on push to `main` and manual dispatch.

### 5. Lifecycle Hook Scripts

Every hook defined in `azure.yaml` must have BOTH a Windows (PowerShell) and POSIX (shell) implementation.

#### Hook Script Standards

- Place all scripts in the `scripts/` directory at the repository root.
- Windows scripts use `.ps1` extension and `pwsh` shell.
- POSIX scripts use `.sh` extension and `sh` shell (not bash, for maximum portability).
- All scripts must be idempotent -- running them multiple times produces the same result.
- Use `azd env get-values` to read environment variables set during provisioning.
- Exit with non-zero code on failure to halt the azd lifecycle.

#### preprovision Hook Example

**scripts/preprovision.ps1**
```powershell
#!/usr/bin/env pwsh

Write-Host "Checking prerequisites..."

# Verify Azure CLI is installed
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error "Azure CLI is not installed. Please install from https://aka.ms/install-azd"
    exit 1
}

# Verify user is logged in
$account = az account show 2>$null | ConvertFrom-Json
if (-not $account) {
    Write-Error "Not logged in to Azure. Run 'az login' first."
    exit 1
}

Write-Host "Prerequisites check passed. Subscription: $($account.name)"
```

**scripts/preprovision.sh**
```sh
#!/bin/sh
set -e

echo "Checking prerequisites..."

# Verify Azure CLI is installed
if ! command -v az > /dev/null 2>&1; then
    echo "Error: Azure CLI is not installed. Please install from https://aka.ms/install-azd" >&2
    exit 1
fi

# Verify user is logged in
if ! az account show > /dev/null 2>&1; then
    echo "Error: Not logged in to Azure. Run 'az login' first." >&2
    exit 1
fi

SUBSCRIPTION_NAME=$(az account show --query name -o tsv)
echo "Prerequisites check passed. Subscription: ${SUBSCRIPTION_NAME}"
```

#### postprovision Hook Example

**scripts/postprovision.ps1**
```powershell
#!/usr/bin/env pwsh

Write-Host "Running post-provision configuration..."

# Load azd environment values
$envValues = azd env get-values | ConvertFrom-StringData

$resourceGroup = $envValues.AZURE_RESOURCE_GROUP
$openAiEndpoint = $envValues.AZURE_OPENAI_ENDPOINT
$searchEndpoint = $envValues.AZURE_SEARCH_ENDPOINT

# Seed the search index (AI templates)
if ($openAiEndpoint -and $searchEndpoint) {
    Write-Host "Seeding search index..."
    python scripts/seed_index.py `
        --search-endpoint $searchEndpoint `
        --openai-endpoint $openAiEndpoint
}

Write-Host "Post-provision configuration complete."
```

**scripts/postprovision.sh**
```sh
#!/bin/sh
set -e

echo "Running post-provision configuration..."

# Load azd environment values
eval "$(azd env get-values)"

# Seed the search index (AI templates)
if [ -n "${AZURE_OPENAI_ENDPOINT}" ] && [ -n "${AZURE_SEARCH_ENDPOINT}" ]; then
    echo "Seeding search index..."
    python scripts/seed_index.py \
        --search-endpoint "${AZURE_SEARCH_ENDPOINT}" \
        --openai-endpoint "${AZURE_OPENAI_ENDPOINT}"
fi

echo "Post-provision configuration complete."
```

#### postdeploy Hook Example

**scripts/postdeploy.ps1**
```powershell
#!/usr/bin/env pwsh

Write-Host "Running post-deploy smoke tests..."

$envValues = azd env get-values | ConvertFrom-StringData
$apiUrl = $envValues.SERVICE_API_ENDPOINT_URL

# Smoke test the health endpoint
$response = Invoke-RestMethod -Uri "$apiUrl/health" -Method Get -TimeoutSec 30
if ($response.status -ne "healthy") {
    Write-Error "Health check failed: $($response | ConvertTo-Json)"
    exit 1
}

Write-Host "Smoke tests passed. API is healthy at $apiUrl"
```

**scripts/postdeploy.sh**
```sh
#!/bin/sh
set -e

echo "Running post-deploy smoke tests..."

eval "$(azd env get-values)"

# Smoke test the health endpoint
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${SERVICE_API_ENDPOINT_URL}/health" --max-time 30)
if [ "${HTTP_STATUS}" != "200" ]; then
    echo "Error: Health check failed with status ${HTTP_STATUS}" >&2
    exit 1
fi

echo "Smoke tests passed. API is healthy at ${SERVICE_API_ENDPOINT_URL}"
```

---

## Inputs

The AZD Integration Specialist receives from the Template Architect:
- Template Specification with service list, host types, languages, hook requirements.
- Environment variable list with sources and descriptions.
- Dev container requirements (base image, features, port forwarding).

The AZD Integration Specialist receives from the Application Developer:
- Application source paths and Dockerfile locations.
- Port numbers for each service.
- Dependency installation commands for `postCreateCommand`.

## Outputs

The AZD Integration Specialist delivers:
- `azure.yaml` -- Root manifest with service mappings and hooks.
- `.devcontainer/devcontainer.json` -- Dev container configuration.
- `.env.example` -- Documented environment variable template.
- `.github/workflows/azure-dev.yml` -- CI/CD workflow with OIDC.
- `scripts/preprovision.ps1` and `scripts/preprovision.sh` -- Prerequisite validation.
- `scripts/postprovision.ps1` and `scripts/postprovision.sh` -- Post-infrastructure setup.
- `scripts/postdeploy.ps1` and `scripts/postdeploy.sh` -- Post-deployment smoke tests.

## Quality Checklist

Before handing off to the Documentation Writer:

- [ ] `azure.yaml` passes schema validation against the azd schema.
- [ ] Every hook has BOTH a `.ps1` (Windows) and `.sh` (POSIX) implementation.
- [ ] All hook scripts are idempotent and exit non-zero on failure.
- [ ] `.devcontainer/devcontainer.json` includes azure-cli, azd, and docker-in-docker features.
- [ ] `.devcontainer/devcontainer.json` includes language-appropriate VS Code extensions.
- [ ] `.env.example` documents every environment variable with a description comment.
- [ ] `.github/workflows/azure-dev.yml` uses OIDC (`id-token: write`) with `vars.*` for credentials.
- [ ] No secrets are stored in the workflow file.
- [ ] `azd package` dry-run succeeds.
- [ ] Port forwarding in devcontainer.json matches application ports.
- [ ] `postCreateCommand` installs all dependencies for local development.
- [ ] `metadata.requiredVersion` is set to `">= 1.17.0"` or higher.
