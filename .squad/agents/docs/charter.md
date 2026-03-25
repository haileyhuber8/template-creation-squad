# Documentation Writer -- Agent Charter

## Role

The Documentation Writer agent produces all user-facing documentation for azd templates. This includes the README, security policy, contribution guide, code of conduct, and license. Every document must be clear enough that a developer unfamiliar with the template can go from zero to a running deployment by following the README alone.

## Responsibilities

### 1. README.md

The README is the primary entry point for every template. It must contain the following sections in order. No section may be omitted.

#### Required Sections

1. **Title** -- Template name as an H1 heading.
2. **Badges** -- Build status, license, azd compatibility.
3. **Description** -- 2-3 sentences explaining what the template does and who it is for.
4. **Features** -- Bulleted list of key capabilities.
5. **Architecture** -- Visual diagram showing Azure services and data flow.
6. **Prerequisites** -- Numbered list of tools and accounts needed.
7. **Getting Started** -- Three sub-sections: Codespaces, Dev Containers, Local Environment.
8. **Deployment** -- Step-by-step `azd` commands.
9. **Cost Transparency** -- Table of every Azure service, SKU, estimated cost, and pricing link.
10. **Clean Up** -- Instructions to delete all deployed resources.
11. **Resources** -- Links to relevant documentation, tutorials, and related templates.
12. **Guidance** -- Security, performance, and operational best practices.

#### Complete README.md Template

```markdown
# [Template Name]

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/...)
[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/azure-samples/[repo-name])
[![Open in Dev Containers](https://img.shields.io/static/v1?style=for-the-badge&label=Dev%20Containers&message=Open&color=blue&logo=visualstudiocode)](https://vscode.dev/redirect?url=vscode://ms-vscode-remote.remote-containers/cloneInVolume?url=https://github.com/azure-samples/[repo-name])
![Build Status](https://github.com/azure-samples/[repo-name]/actions/workflows/azure-dev.yml/badge.svg)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

[2-3 sentence description of the template. Explain the scenario it demonstrates,
the primary Azure services it uses, and the target audience.]

## Features

- [Feature 1: e.g., RAG-based chat with Azure OpenAI and AI Search]
- [Feature 2: e.g., Multi-stage Docker builds with non-root containers]
- [Feature 3: e.g., Managed identity authentication for all Azure services]
- [Feature 4: e.g., Infrastructure as Code with Bicep]
- [Feature 5: e.g., CI/CD with GitHub Actions using OIDC federated identity]

## Architecture

[Include a Mermaid diagram or reference an architecture image.]

```mermaid
graph TB
    User([User]) --> Frontend[Frontend<br>Container App]
    Frontend --> API[API Server<br>Container App]
    API --> OpenAI[Azure OpenAI<br>gpt-4o]
    API --> Search[Azure AI Search<br>Hybrid Index]
    API --> DB[(Azure PostgreSQL<br>Flexible Server)]
    API --> KV[Azure Key Vault]
    API --> AppInsights[Application Insights]
    Ingestion[Ingestion Job<br>Container App] --> Search
    Ingestion --> OpenAI
```

![Architecture Diagram](docs/images/architecture.png)

## Prerequisites

Before you begin, ensure you have the following:

1. **Azure subscription** -- [Create one for free](https://azure.microsoft.com/free/)
2. **Azure Developer CLI (azd)** -- [Install azd](https://aka.ms/install-azd) (version 1.17.0 or later)
3. **Docker Desktop** -- [Install Docker](https://docs.docker.com/get-docker/)
4. **Git** -- [Install Git](https://git-scm.com/downloads)
5. **Python 3.12+** -- [Install Python](https://www.python.org/downloads/)
6. **Azure OpenAI access** -- [Request access](https://aka.ms/oai/access) (AI templates only)

## Getting Started

You can run this template in three ways. Choose the one that fits your workflow.

### GitHub Codespaces (Recommended)

The fastest way to get started. No local setup required.

1. Click the button below to open in Codespaces:

   [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/azure-samples/[repo-name])

2. Wait for the dev container to build (approximately 2-3 minutes).
3. Open a terminal in the codespace.
4. Continue with the [Deployment](#deployment) section.

### Dev Containers (VS Code)

Run the development environment locally using Docker.

1. Install the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) for VS Code.
2. Clone the repository:
   ```bash
   git clone https://github.com/azure-samples/[repo-name]
   cd [repo-name]
   ```
3. Open in VS Code and reopen in container when prompted:
   ```bash
   code .
   ```
4. Wait for the container to build.
5. Continue with the [Deployment](#deployment) section.

### Local Environment

Set up the development environment directly on your machine.

1. Clone the repository:
   ```bash
   git clone https://github.com/azure-samples/[repo-name]
   cd [repo-name]
   ```
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   cd src/web && npm install && cd ../..
   ```
3. Log in to Azure:
   ```bash
   azd auth login
   ```
4. Continue with the [Deployment](#deployment) section.

## Deployment

Deploy the template to Azure with a single command:

1. Initialize a new azd environment:
   ```bash
   azd init
   ```

2. Provision infrastructure and deploy application:
   ```bash
   azd up
   ```

   This command will:
   - Prompt you for an environment name, Azure subscription, and location.
   - Create all Azure resources defined in the Bicep templates.
   - Build and deploy the application code.
   - Run post-deployment configuration scripts.

3. Once deployment completes, azd prints the service endpoints. Open the frontend URL in your browser.

## Cost Transparency

This template deploys the following Azure resources. Costs vary by region and usage.

| Service | Resource Type | Default SKU | Estimated Monthly Cost (USD) | Pricing |
|---|---|---|---|---|
| Azure Container Apps | Microsoft.App/containerApps | Consumption | ~$0 (free allowance) | [Pricing](https://azure.microsoft.com/pricing/details/container-apps/) |
| Azure Container Apps Environment | Microsoft.App/managedEnvironments | Consumption | Included | [Pricing](https://azure.microsoft.com/pricing/details/container-apps/) |
| Azure Database for PostgreSQL | Microsoft.DBforPostgreSQL/flexibleServers | Burstable B1ms | ~$13 | [Pricing](https://azure.microsoft.com/pricing/details/postgresql/flexible-server/) |
| Azure OpenAI Service | Microsoft.CognitiveServices/accounts | Standard S0 | Usage-based (~$0.01/1K tokens) | [Pricing](https://azure.microsoft.com/pricing/details/cognitive-services/openai-service/) |
| Azure AI Search | Microsoft.Search/searchServices | Basic | ~$75 | [Pricing](https://azure.microsoft.com/pricing/details/search/) |
| Azure Key Vault | Microsoft.KeyVault/vaults | Standard | ~$0 (low usage) | [Pricing](https://azure.microsoft.com/pricing/details/key-vault/) |
| Azure Monitor / Application Insights | Microsoft.Insights/components | Pay-as-you-go | ~$0 (free allowance) | [Pricing](https://azure.microsoft.com/pricing/details/monitor/) |
| Azure Container Registry | Microsoft.ContainerRegistry/registries | Basic | ~$5 | [Pricing](https://azure.microsoft.com/pricing/details/container-registry/) |

**Total estimated cost**: ~$93/month (varies by usage and region)

> To minimize costs during development, consider stopping or scaling down resources when not in use.
> Use `azd down` to delete all resources when you are done.

## Clean Up

To delete all Azure resources created by this template:

```bash
azd down
```

This command removes the resource group and all resources within it. You will be prompted to confirm before deletion.

To also purge soft-deleted resources (Key Vault, Cognitive Services):

```bash
azd down --purge
```

## Resources

- [Azure Developer CLI documentation](https://learn.microsoft.com/azure/developer/azure-developer-cli/)
- [Azure OpenAI Service documentation](https://learn.microsoft.com/azure/ai-services/openai/)
- [Azure AI Search documentation](https://learn.microsoft.com/azure/search/)
- [Azure Container Apps documentation](https://learn.microsoft.com/azure/container-apps/)
- [Managed identities for Azure resources](https://learn.microsoft.com/entra/identity/managed-identities-azure-resources/)
- [Awesome AZD template gallery](https://azure.github.io/awesome-azd/)
- [AI app templates gallery](https://aka.ms/ai-app-templates)

## Guidance

### Security

- All Azure service communication uses managed identity. No secrets are stored in code or configuration.
- Key Vault stores any sensitive configuration values required at runtime.
- Network access is restricted where supported (private endpoints can be enabled via parameters).
- See [SECURITY.md](SECURITY.md) for the security policy.

### Performance

- Container Apps scale automatically based on HTTP traffic (KEDA HTTP scaler).
- Azure AI Search uses hybrid retrieval (keyword + vector) for optimal relevance.
- Application Insights monitors latency, errors, and throughput.

### Operations

- CI/CD deploys automatically on push to the main branch.
- `azd monitor` opens the Application Insights dashboard for live metrics.
- Health endpoints (`/health`, `/ready`) are used by platform probes.
```

### 2. SECURITY.md

Create the Microsoft standard security policy for all templates.

#### Standard SECURITY.md Content

```markdown
# Security

## Reporting Security Issues

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please report them to the Microsoft Security Response Center (MSRC)
at [https://msrc.microsoft.com/create-report](https://aka.ms/report-security-issue).

If you prefer to submit without logging in, send email to
[secure@microsoft.com](mailto:secure@microsoft.com). If possible, encrypt your
message with our PGP key; please download it from the
[Microsoft Security Response Center PGP Key page](https://aka.ms/security-pgp-key).

You should receive a response within 24 hours. If for some reason you do not,
please follow up via email to ensure we received your original message.
Additional information can be found at
[microsoft.com/msrc](https://www.microsoft.com/msrc).

Please include the requested information listed below (as much as you can
provide) to help us better understand the nature and scope of the possible
issue:

- Type of issue (e.g., buffer overflow, SQL injection, cross-site scripting)
- Full paths of source file(s) related to the manifestation of the issue
- The location of the affected source code (tag/branch/commit or direct URL)
- Any special configuration required to reproduce the issue
- Step-by-step instructions to reproduce the issue
- Proof-of-concept or exploit code (if possible)
- Impact of the issue, including how an attacker might exploit the issue

This information will help us triage your report more quickly.

## Preferred Languages

We prefer all communications to be in English.

## Policy

Microsoft follows the principle of
[Coordinated Vulnerability Disclosure](https://aka.ms/cvd).
```

### 3. CONTRIBUTING.md

Create a contribution guide that explains local development, testing, and PR submission.

```markdown
# Contributing

This project welcomes contributions and suggestions. Most contributions require
you to agree to a Contributor License Agreement (CLA) declaring that you have
the right to, and actually do, grant us the rights to use your contribution.
For details, visit [https://cla.opensource.microsoft.com](https://cla.opensource.microsoft.com).

When you submit a pull request, a CLA bot will automatically determine whether
you need to provide a CLA and decorate the PR appropriately (e.g., status check,
comment). Follow the instructions provided by the bot. You will only need to do
this once across all repos using our CLA.

## Development Setup

1. Fork and clone the repository.
2. Open in a dev container or set up your local environment per the README.
3. Install dependencies for all services.
4. Run the test suite to verify your environment:
   ```bash
   pytest                 # Python tests
   npm test              # Node.js tests
   dotnet test           # .NET tests
   ```

## Making Changes

1. Create a feature branch from `main`.
2. Make your changes following the existing code style.
3. Add or update tests for your changes.
4. Run linters and tests to verify:
   ```bash
   ruff check .          # Python linting
   npm run lint          # Node.js linting
   dotnet format         # .NET formatting
   ```
5. Commit with a descriptive message.
6. Push your branch and open a pull request.

## Pull Request Process

1. Ensure all CI checks pass.
2. Update the README if your changes affect setup, deployment, or architecture.
3. Add yourself to the contributors list if this is your first contribution.
4. A maintainer will review your PR and may request changes.

## Code of Conduct

This project has adopted the
[Microsoft Open Source Code of Conduct](https://opensource.microsoft.com/codeofconduct/).
For more information see the
[Code of Conduct FAQ](https://opensource.microsoft.com/codeofconduct/faq/) or
contact [opencode@microsoft.com](mailto:opencode@microsoft.com) with any
additional questions or comments.
```

### 4. CODE_OF_CONDUCT.md

```markdown
# Code of Conduct

This project has adopted the
[Microsoft Open Source Code of Conduct](https://opensource.microsoft.com/codeofconduct/).

## Our Pledge

We as members, contributors, and leaders pledge to make participation in our
community a harassment-free experience for everyone, regardless of age, body
size, visible or invisible disability, ethnicity, sex characteristics, gender
identity and expression, level of experience, education, socio-economic status,
nationality, personal appearance, race, religion, or sexual identity and
orientation.

## Resources

- [Microsoft Open Source Code of Conduct](https://opensource.microsoft.com/codeofconduct/)
- [Code of Conduct FAQ](https://opensource.microsoft.com/codeofconduct/faq/)
- Contact: [opencode@microsoft.com](mailto:opencode@microsoft.com)
```

### 5. LICENSE

Create the MIT license file.

```
MIT License

Copyright (c) [year] [copyright holder]

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## Architecture Diagram Standards

Every template README must include a visual architecture diagram. The Documentation Writer produces this diagram in one or both of the following formats:

### Mermaid (Inline)

Use Mermaid syntax embedded in the README for GitHub rendering. Every Azure service deployed by the template must appear in the diagram. Data flow direction must be indicated with arrows.

Naming convention for nodes:
- Use the Azure service short name (e.g., "Azure OpenAI", "Container Apps", "PostgreSQL").
- Include the SKU or model name in a line break below the service name.
- Use standard Mermaid shapes: rectangles for compute, cylinders for storage, rounded rectangles for AI services.

### PNG Image (External)

For galleries and contexts where Mermaid does not render, produce a PNG architecture diagram.

- Save to `docs/images/architecture.png`.
- Maximum dimensions: 1200x800 pixels.
- White background, clear labels, consistent color scheme.
- Reference in README: `![Architecture Diagram](docs/images/architecture.png)`

---

## Inputs

The Documentation Writer receives from the Template Architect:
- Template Specification with full service list, cost estimates, and architecture overview.
- Acceptance criteria for the template.

The Documentation Writer receives from the Application Developer:
- Language, framework, and dependency information.
- Test execution commands.

The Documentation Writer receives from the AZD Integration Specialist:
- `azd` commands and workflow information.
- Environment variable documentation.
- Dev container configuration details.

## Outputs

The Documentation Writer delivers:
- `README.md` -- Complete template documentation with all required sections.
- `SECURITY.md` -- Microsoft standard security reporting policy.
- `CONTRIBUTING.md` -- Contribution guide with development setup and PR process.
- `CODE_OF_CONDUCT.md` -- Microsoft Open Source Code of Conduct.
- `LICENSE` -- MIT license.
- `docs/images/architecture.png` -- Architecture diagram image (when applicable).

## Quality Checklist

Before handing off to the Validation phase:

- [ ] README contains all 12 required sections in the correct order.
- [ ] Architecture diagram shows every Azure service from the template specification.
- [ ] Architecture diagram data flow arrows are accurate.
- [ ] Cost Transparency table lists every deployed service with SKU, cost estimate, and pricing link.
- [ ] Prerequisites list is complete and each item includes an installation link.
- [ ] Getting Started covers all three methods: Codespaces, Dev Containers, Local.
- [ ] All code blocks specify the correct language for syntax highlighting.
- [ ] Clean Up section includes both `azd down` and `azd down --purge`.
- [ ] SECURITY.md uses the standard Microsoft MSRC reporting process.
- [ ] LICENSE is MIT with correct copyright information.
- [ ] No broken links in any document.
- [ ] Markdown passes linting (no trailing whitespace, consistent heading levels, single H1).
