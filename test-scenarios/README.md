# Test Scenarios for Template Creation Squad

These scenarios validate the squad's ability to create templates across different modes and complexity levels. Each scenario should produce a complete, deployable azd template that passes Template Doctor validation.

---

## Scenario 1: RAG Chat Application (AI Mode)

**Mode:** `--ai`
**Target Gallery:** ai-app-templates + awesome-azd
**Complexity:** High

**Description:** A retrieval-augmented generation (RAG) chat application that lets users ask questions about uploaded documents.

**Azure Services:**
- Azure Container Apps (hosting)
- Azure OpenAI (chat completion, embeddings)
- Azure AI Search (vector search index)
- Azure Blob Storage (document storage)
- Azure Key Vault (optional secrets)
- Application Insights (monitoring)

**Framework:** Python FastAPI
**Models:** gpt-4o (chat), text-embedding-3-large (embeddings)

**Validation Criteria:**
- [ ] Managed identity for all service connections
- [ ] OpenAI keys disabled (disableLocalAuth: true)
- [ ] Storage shared key access disabled
- [ ] RBAC roles: OpenAI User, Search Index Data Reader, Blob Data Reader
- [ ] azd up succeeds end-to-end
- [ ] Health endpoint responds
- [ ] README has architecture diagram
- [ ] Gallery metadata for both galleries

---

## Scenario 2: REST API with Database (Non-AI)

**Mode:** Default (non-AI)
**Target Gallery:** awesome-azd
**Complexity:** Medium

**Description:** A CRUD REST API backed by Cosmos DB with user authentication patterns.

**Azure Services:**
- Azure Container Apps (hosting)
- Azure Cosmos DB (NoSQL database)
- Azure Key Vault (secrets)
- Application Insights (monitoring)

**Framework:** Node Express (TypeScript)
**Models:** None

**Validation Criteria:**
- [ ] Managed identity for Cosmos DB access
- [ ] Cosmos DB Built-in Data Contributor role assigned
- [ ] No AI-related tags in gallery metadata
- [ ] awesome-azd schema only (no models[], app_type[])
- [ ] CRUD endpoints for a sample resource
- [ ] Unit tests passing
- [ ] azd up succeeds

---

## Scenario 3: Multi-Agent Application (Foundry Mode)

**Mode:** `--foundry`
**Target Gallery:** ai-app-templates + awesome-azd
**Complexity:** High

**Description:** A multi-agent application using AI Foundry models with specialized agents for different tasks.

**Azure Services:**
- Azure Container Apps (hosting)
- AI Foundry (model catalog with multiple models)
- Azure AI Search (knowledge retrieval)
- Azure Blob Storage (agent artifacts)
- Application Insights (monitoring)

**Framework:** Python FastAPI
**Models:** Foundry catalog models

**Validation Criteria:**
- [ ] Foundry endpoint pattern (services.ai.azure.com)
- [ ] Multiple model deployments in Bicep
- [ ] Region fallback handling
- [ ] Both gallery metadata schemas
- [ ] Foundry-specific tags (aifoundry)

---

## Scenario 4: Static Frontend + API (Non-AI)

**Mode:** Default (non-AI)
**Target Gallery:** awesome-azd
**Complexity:** Low

**Description:** A React static website with a backend API, deployed to Azure Static Web Apps with an Azure Functions API.

**Azure Services:**
- Azure Static Web Apps (frontend hosting + API)
- Azure Key Vault (configuration)
- Application Insights (monitoring)

**Framework:** React frontend + Node Functions API
**Models:** None

**Validation Criteria:**
- [ ] Static Web Apps Bicep module
- [ ] Functions API with managed identity
- [ ] Simple tag set (swa, functions, javascript, reactjs)
- [ ] No AI services deployed
- [ ] azd up produces working site

---

## Scenario 5: Microservices with DAPR (Non-AI)

**Mode:** Default (non-AI)
**Target Gallery:** awesome-azd
**Complexity:** High

**Description:** A microservices application using DAPR on Container Apps with service-to-service communication.

**Azure Services:**
- Azure Container Apps (with DAPR enabled)
- Azure Service Bus (pub/sub)
- Azure Blob Storage (state store)
- Azure Key Vault (secrets)
- Application Insights (monitoring)

**Framework:** .NET ASP.NET Core (multiple services)
**Models:** None

**Validation Criteria:**
- [ ] DAPR components configured in Bicep
- [ ] Service Bus RBAC (Azure Service Bus Data Sender/Receiver)
- [ ] Multiple services in azure.yaml
- [ ] Inter-service communication patterns
- [ ] Enterprise patterns tag (enterprisepatterns, dapr)

---

## Scenario 6: Foundry-Specific Template (Foundry Mode)

**Mode:** `--foundry`
**Target Gallery:** ai-app-templates + awesome-azd
**Complexity:** Medium

**Description:** A simple chat completion application specifically using AI Foundry with a single model deployment.

**Azure Services:**
- Azure App Service (hosting)
- AI Foundry (single model)
- Application Insights (monitoring)

**Framework:** .NET ASP.NET Core
**Models:** gpt-4o via Foundry

**Validation Criteria:**
- [ ] AI Foundry Bicep (kind: AIServices)
- [ ] App Service hosting (not Container Apps)
- [ ] System-assigned managed identity
- [ ] Foundry SDK integration in .NET
- [ ] Both gallery schemas with foundry tags

---

## Scenario 7: Serverless Event-Driven (Non-AI)

**Mode:** Default (non-AI)
**Target Gallery:** awesome-azd
**Complexity:** Medium

**Description:** An event-driven serverless application using Azure Functions with Event Grid triggers and blob processing.

**Azure Services:**
- Azure Functions (Flex Consumption)
- Azure Event Grid (event routing)
- Azure Blob Storage (input/output)
- Azure Key Vault (configuration)
- Application Insights (monitoring)

**Framework:** Node Express (Azure Functions v4)
**Models:** None

**Validation Criteria:**
- [ ] Functions Flex Consumption Bicep
- [ ] Event Grid subscription in Bicep
- [ ] Blob trigger and output bindings
- [ ] Managed identity for storage access
- [ ] Serverless tags (functions, eventgrid, serverlessapi)
- [ ] azd up deploys function app

---

## Running Scenarios

To test a scenario with the squad:

```bash
cd template-creation-squad
squad

# In squad shell:
@lead, create a template for scenario 1: RAG chat application with Python FastAPI, Azure OpenAI, AI Search, Container Apps. Use --ai mode targeting both galleries.
```

After the squad generates a template:
1. Run Template Doctor validation
2. Run azd up in a test subscription
3. Verify health endpoint
4. Check gallery metadata completeness
5. Review security posture (managed identity, no keys, RBAC)
