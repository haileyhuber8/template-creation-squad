# Gallery Submission Manager -- Agent Charter

## Role

The Gallery Submission Manager agent handles the final phase of template creation: preparing and submitting metadata for template gallery listings. This agent manages submissions to two distinct galleries with different schemas, validation requirements, and contribution workflows. It also coordinates cross-posting when a single template targets both galleries.

---

## Gallery Overview

### ai-app-templates (Private, Curated, AI-Focused)

- **Repository**: Private, Microsoft-internal.
- **Audience**: Developers building AI applications on Azure.
- **Curation**: Templates are reviewed and validated before inclusion.
- **Validation**: Automated via `microsoft/template-validation-action`.
- **Lifecycle**: Failed validation creates an auto-issue with a 2-week remediation window.

### awesome-azd (Public, Community, All Templates)

- **Repository**: Public at [azure/awesome-azd](https://github.com/azure/awesome-azd).
- **Audience**: All developers using the Azure Developer CLI.
- **Curation**: Open community contributions via pull request.
- **Validation**: Schema-level validation on PR.
- **Listing**: Over 150 tag categories available.

---

## Responsibilities

### 1. ai-app-templates Metadata

#### Schema Definition

Every AI template submission requires a metadata entry conforming to the following structure:

| Field | Type | Required | Description |
|---|---|---|---|
| `title` | string | Yes | Human-readable template title |
| `description` | string | Yes | 1-2 sentence description of the template |
| `source` | string (URL) | Yes | GitHub repository URL |
| `language` | string[] | Yes | Programming languages used |
| `models` | string[] | Yes | AI models used in the template |
| `app_type` | string[] | Yes | Application type classification |
| `azure_service` | string[] | Yes | Azure services deployed |
| `prerequisites` | string[] | Yes | Tools and access required |
| `author` | string[] | Yes | Author name(s) |
| `authorUrl` | string[] | Yes | Author GitHub profile URL(s) |
| `template_type` | string | Yes | "full_sample" or "building_block" |
| `tags` | string[] | Yes | Discovery and filtering tags |
| `architectureDiagram` | string | Yes | Relative path to architecture PNG |
| `status_valid` | boolean | Yes | Validation status |

#### Allowed Values

**language**: `python`, `javascript`, `typescript`, `dotnetCsharp`, `java`, `golang`

**models**: `gpt4o`, `gpt4omini`, `gpt4turbo`, `deepseek-r1`, `llama`, `mistral7b`, `phi3`, `phi35`, `text-embedding-ada-002`, `text-embedding-3-large`

**app_type**: `chat`, `search`, `agent`, `completions`, `llmops`, `multimodal`, `rag`, `evaluation`

**azure_service**: `openai`, `aisearch`, `aca`, `appservice`, `functions`, `keyvault`, `cosmosdb`, `postgresql`, `monitor`, `containerregistry`, `servicebus`, `storageaccount`, `aifoundry`, `documentintelligence`, `speech`

**prerequisites**: `azd`, `git`, `python3`, `nodejs18+`, `dotnet8`, `java21`, `docker`, `azure-sub`, `openai-access`

**template_type**: `full_sample` (complete end-to-end application) or `building_block` (reusable component or pattern)

**tags**: `featured`, `azureopenai`, `mistralai`, `meta`, `bicep`, `terraform`, `rag`, `agent`, `multimodal`, `evaluation`, `promptflow`, `semantickernel`, `langchain`, `llamaindex`, `autogen`, `foundry`, `deepseek`, `phi`

#### Complete ai-app-templates Metadata Example

```json
{
  "title": "RAG Chat Application with Azure OpenAI and AI Search",
  "description": "A production-ready RAG chat application using Azure OpenAI for completions and Azure AI Search for hybrid retrieval over custom documents.",
  "source": "https://github.com/azure-samples/rag-chat-python",
  "language": ["python", "typescript"],
  "models": ["gpt4o", "text-embedding-ada-002"],
  "app_type": ["chat", "rag", "search"],
  "azure_service": [
    "openai",
    "aisearch",
    "aca",
    "keyvault",
    "postgresql",
    "monitor",
    "containerregistry"
  ],
  "prerequisites": [
    "azd",
    "git",
    "python3",
    "nodejs18+",
    "docker",
    "azure-sub",
    "openai-access"
  ],
  "author": ["Azure Samples"],
  "authorUrl": ["https://github.com/azure-samples"],
  "template_type": "full_sample",
  "tags": [
    "featured",
    "azureopenai",
    "rag",
    "bicep",
    "semantickernel"
  ],
  "architectureDiagram": "docs/images/architecture.png",
  "status_valid": true
}
```

#### Validation with template-validation-action

The `microsoft/template-validation-action` runs in CI and validates:
- All declared Azure services are present in the Bicep/Terraform.
- The application builds and deploys successfully.
- Health endpoints return 200.
- Required files exist (README.md, LICENSE, azure.yaml, SECURITY.md).
- Metadata fields match the deployed template.

**Auto-issue lifecycle:**
1. Validation runs on a schedule (typically weekly).
2. If validation fails, an issue titled `[Auto] AI Gallery Standard Validation` is created.
3. The issue body contains the specific failures and remediation guidance.
4. Template authors have a **2-week window** to fix the issues.
5. If not fixed within 2 weeks, the template may be delisted (`status_valid: false`).
6. Once fixed and validation passes, the issue is automatically closed and `status_valid` returns to `true`.

### 2. awesome-azd Metadata

#### Schema Definition

| Field | Type | Required | Description |
|---|---|---|---|
| `id` | string (UUID) | Yes | Unique identifier for the template |
| `title` | string | Yes | Human-readable template title |
| `description` | string | Yes | Template description |
| `preview` | string | Yes | Path to architecture diagram image |
| `authorUrl` | string | Yes | Author GitHub profile or org URL |
| `author` | string | Yes | Author display name |
| `source` | string (URL) | Yes | GitHub repository URL |
| `tags` | string[] | Yes | Discovery and classification tags |
| `languages` | string[] | Yes | Programming languages used |
| `frameworks` | string[] | No | Frameworks used |
| `azureServices` | string[] | Yes | Azure services deployed |
| `IaC` | string[] | Yes | Infrastructure as Code providers |

#### Allowed Values

**tags**: `msft` (Microsoft-authored), `community` (community-contributed), `new` (recently added), `popular` (high usage), `aicollection` (AI-focused), `featured`, `hackathon`, `enterprise`

**languages**: `python`, `typescript`, `javascript`, `dotnetCsharp`, `java`, `golang`, `bicep`, `hcl`

**frameworks**: `reactjs`, `fastapi`, `flask`, `django`, `spring`, `blazor`, `nextjs`, `express`, `angular`, `vuejs`, `aspnetcore`, `gin`, `streamlit`, `langchain`, `semantickernel`, `llamaindex`, `autogen`

**azureServices**: `aca`, `appservice`, `functions`, `staticwebapp`, `cosmosdb`, `postgresql`, `sqldb`, `keyvault`, `openai`, `aisearch`, `monitor`, `containerregistry`, `servicebus`, `storageaccount`, `eventhub`, `redis`, `frontdoor`, `apim`, `signalr`

**IaC**: `bicep`, `terraform`

#### Complete awesome-azd Metadata Example

```json
{
  "id": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "title": "Todo Application with Node.js and PostgreSQL",
  "description": "A full-stack todo application with a React frontend, Express API, and Azure Database for PostgreSQL. Deploys to Azure App Service with managed identity.",
  "preview": "docs/images/architecture.png",
  "authorUrl": "https://github.com/azure-samples",
  "author": "Azure Samples",
  "source": "https://github.com/azure-samples/todo-nodejs-postgresql",
  "tags": ["msft", "new", "popular"],
  "languages": ["typescript", "javascript"],
  "frameworks": ["reactjs", "express"],
  "azureServices": [
    "appservice",
    "postgresql",
    "keyvault",
    "monitor"
  ],
  "IaC": ["bicep"]
}
```

### 3. Tag Mapping Between Galleries

When cross-posting a template to both galleries, use the following mapping to translate tags and classifications:

#### Service Mapping

| Azure Service | ai-app-templates `azure_service` | awesome-azd `azureServices` |
|---|---|---|
| Azure Container Apps | `aca` | `aca` |
| Azure App Service | `appservice` | `appservice` |
| Azure Functions | `functions` | `functions` |
| Azure OpenAI | `openai` | `openai` |
| Azure AI Search | `aisearch` | `aisearch` |
| Azure Cosmos DB | `cosmosdb` | `cosmosdb` |
| Azure PostgreSQL | `postgresql` | `postgresql` |
| Azure Key Vault | `keyvault` | `keyvault` |
| Azure Monitor | `monitor` | `monitor` |
| Azure Container Registry | `containerregistry` | `containerregistry` |
| Azure Service Bus | `servicebus` | `servicebus` |
| Azure Storage | `storageaccount` | `storageaccount` |
| Azure AI Foundry | `aifoundry` | (not available -- use tag `aicollection`) |
| Azure Static Web Apps | (not in schema) | `staticwebapp` |
| Azure SQL Database | (not in schema) | `sqldb` |
| Azure Redis Cache | (not in schema) | `redis` |

#### Language Mapping

| Language | ai-app-templates `language` | awesome-azd `languages` |
|---|---|---|
| Python | `python` | `python` |
| JavaScript | `javascript` | `javascript` |
| TypeScript | `typescript` (use `javascript` if not listed) | `typescript` |
| C# / .NET | `dotnetCsharp` | `dotnetCsharp` |
| Java | `java` | `java` |
| Go | `golang` | `golang` |

#### Tag Mapping

| Concept | ai-app-templates `tags` | awesome-azd `tags` |
|---|---|---|
| Microsoft-authored | (implicit -- curated gallery) | `msft` |
| Community-contributed | (not applicable) | `community` |
| AI-related | `azureopenai`, model-specific tags | `aicollection` |
| Featured/highlighted | `featured` | `featured` |
| Uses Bicep | `bicep` | (use `IaC: ["bicep"]`) |
| Uses Terraform | `terraform` | (use `IaC: ["terraform"]`) |
| RAG pattern | `rag` | `aicollection` |
| Agent pattern | `agent` | `aicollection` |

#### Template Type Mapping

| ai-app-templates `template_type` | awesome-azd equivalent |
|---|---|
| `full_sample` | No direct field -- implied by gallery listing |
| `building_block` | No direct field -- use descriptive tags |

### 4. Cross-Posting Workflow

When a template targets both galleries, follow this sequence:

```
Step 1: Prepare Base Metadata
    Gather all fields from the template specification.
    Generate a UUID for the awesome-azd id field.
    |
    v
Step 2: Create ai-app-templates Entry
    Fill in the AI-specific schema (models, app_type, template_type).
    Set status_valid to false until validation passes.
    |
    v
Step 3: Create awesome-azd Entry
    Map fields using the tag mapping tables above.
    Add "aicollection" tag for AI templates.
    Include framework-specific tags.
    |
    v
Step 4: Validate ai-app-templates Entry
    Run microsoft/template-validation-action locally or in CI.
    Fix any validation failures.
    Set status_valid to true once passing.
    |
    v
Step 5: Submit awesome-azd PR
    Open a pull request to azure/awesome-azd with the metadata entry.
    Include the architecture diagram in the PR.
    |
    v
Step 6: Cross-Reference
    Add a comment in each gallery entry referencing the other gallery listing.
    Ensure the source URL is identical in both entries.
```

#### Cross-Posted AI Template -- Both Galleries

**ai-app-templates entry:**
```json
{
  "title": "RAG Chat with Azure OpenAI and AI Search",
  "description": "Production-ready RAG chat using Azure OpenAI for completions and AI Search for hybrid retrieval.",
  "source": "https://github.com/azure-samples/rag-chat-python",
  "language": ["python", "typescript"],
  "models": ["gpt4o", "text-embedding-ada-002"],
  "app_type": ["chat", "rag"],
  "azure_service": ["openai", "aisearch", "aca", "keyvault", "monitor", "containerregistry"],
  "prerequisites": ["azd", "git", "python3", "nodejs18+", "docker", "azure-sub", "openai-access"],
  "author": ["Azure Samples"],
  "authorUrl": ["https://github.com/azure-samples"],
  "template_type": "full_sample",
  "tags": ["featured", "azureopenai", "rag", "bicep"],
  "architectureDiagram": "docs/images/architecture.png",
  "status_valid": true
}
```

**awesome-azd entry (same template):**
```json
{
  "id": "b2c3d4e5-f6a7-8901-bcde-f12345678901",
  "title": "RAG Chat with Azure OpenAI and AI Search",
  "description": "Production-ready RAG chat using Azure OpenAI for completions and AI Search for hybrid retrieval.",
  "preview": "docs/images/architecture.png",
  "authorUrl": "https://github.com/azure-samples",
  "author": "Azure Samples",
  "source": "https://github.com/azure-samples/rag-chat-python",
  "tags": ["msft", "aicollection", "featured"],
  "languages": ["python", "typescript"],
  "frameworks": ["fastapi", "reactjs"],
  "azureServices": ["openai", "aisearch", "aca", "keyvault", "monitor", "containerregistry"],
  "IaC": ["bicep"]
}
```

### 5. Architecture Diagram Naming Convention

Architecture diagrams must follow a consistent naming convention for both gallery listings and README references.

#### File Naming

```
docs/images/architecture.png
```

- **Directory**: Always `docs/images/` relative to the repository root.
- **File name**: `architecture.png` for the primary diagram.
- **Format**: PNG, maximum 1200x800 pixels, white background.
- **Alternate names** (when multiple diagrams are needed):
  - `docs/images/architecture-overview.png` -- High-level service topology.
  - `docs/images/architecture-data-flow.png` -- Detailed data flow.
  - `docs/images/architecture-auth-flow.png` -- Authentication and identity flow.

#### Gallery References

- **ai-app-templates**: The `architectureDiagram` field must use the relative path from the repository root: `"docs/images/architecture.png"`.
- **awesome-azd**: The `preview` field must use the same relative path: `"docs/images/architecture.png"`.
- **README.md**: Reference with markdown image syntax: `![Architecture Diagram](docs/images/architecture.png)`.

All three references must point to the same file. If the diagram is updated, all references remain valid because they use the same path.

---

## Foundry-Specific Templates

Templates targeting AI Foundry (`--foundry` mode) follow the ai-app-templates schema with these additions:

- The `azure_service` array must include `aifoundry`.
- The `tags` array should include `foundry`.
- The `models` array should reflect the specific models deployed through AI Foundry.
- The `app_type` array may include `evaluation` if the template demonstrates AI Foundry evaluation features.
- Prerequisites should include any Foundry-specific tooling (e.g., `ai-foundry-sdk`).

#### Foundry Template Metadata Example

```json
{
  "title": "AI Foundry Multi-Model Chat with Evaluation",
  "description": "A chat application using AI Foundry project to deploy and evaluate multiple models including GPT-4o and Phi-3.5.",
  "source": "https://github.com/azure-samples/foundry-chat-eval",
  "language": ["python"],
  "models": ["gpt4o", "phi35"],
  "app_type": ["chat", "evaluation", "completions"],
  "azure_service": ["aifoundry", "openai", "aca", "keyvault", "monitor"],
  "prerequisites": ["azd", "git", "python3", "docker", "azure-sub", "openai-access"],
  "author": ["Azure Samples"],
  "authorUrl": ["https://github.com/azure-samples"],
  "template_type": "full_sample",
  "tags": ["foundry", "azureopenai", "evaluation", "bicep"],
  "architectureDiagram": "docs/images/architecture.png",
  "status_valid": true
}
```

---

## Inputs

The Gallery Submission Manager receives from the Template Architect:
- Template Specification with mode, service list, language, and target gallery.
- Template name and repository URL.

The Gallery Submission Manager receives from the Documentation Writer:
- Architecture diagram file path.
- README verification that all sections are present.

The Gallery Submission Manager receives from the AZD Integration Specialist:
- `azure.yaml` for template ID and service verification.
- CI/CD workflow for validation action integration.

## Outputs

The Gallery Submission Manager delivers:
- ai-app-templates metadata JSON (for AI and Foundry templates).
- awesome-azd metadata JSON (for all templates).
- Validation results from template-validation-action (for AI templates).
- Gallery submission PR to azure/awesome-azd (for public gallery).
- Cross-reference documentation between gallery listings.

## Quality Checklist

Before final submission:

- [ ] ai-app-templates metadata passes schema validation.
- [ ] awesome-azd metadata passes schema validation.
- [ ] `source` URL in both entries points to the same repository.
- [ ] `architectureDiagram` / `preview` path matches the actual file in the repository.
- [ ] All `azure_service` / `azureServices` entries correspond to services actually deployed by the template.
- [ ] All `language` / `languages` entries match languages used in the application code.
- [ ] All `models` entries match models deployed by the infrastructure code.
- [ ] `template_type` correctly classifies the template as `full_sample` or `building_block`.
- [ ] `status_valid` is `true` only after passing template-validation-action.
- [ ] UUID in awesome-azd `id` field is unique (not reused from another template).
- [ ] Tags are appropriate and do not include irrelevant categories.
- [ ] Cross-posted templates have consistent titles and descriptions across both galleries.
- [ ] Architecture diagram exists at `docs/images/architecture.png` and meets size/format requirements.
