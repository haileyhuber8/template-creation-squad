# Work Routing

How to decide who handles what.

## Routing Table

| Work Type | Route To | Examples |
|-----------|----------|----------|
| Scenario design | lead | Template architecture, scope, service selection, mode decision (non-AI/AI/Foundry) |
| Infrastructure | infra | Bicep modules, managed identity, Key Vault, RBAC, networking, monitoring |
| Application code | app | Source code, SDK integration, Docker, tests, health endpoints |
| AZD integration | azd | azure.yaml, devcontainer, lifecycle hooks, .env.example, GitHub Actions workflow |
| Security review | security | Security audit, credential scanning, OSSF, managed identity validation |
| Documentation | docs | README, architecture diagrams, guides, SECURITY.md, CONTRIBUTING.md |
| Quality validation | validator | Template Doctor 6-category checks, PSRule, compliance report |
| AI models | foundry | Azure OpenAI and Foundry model deployment, SDK patterns, region handling |
| Gallery submission | gallery | ai-app-templates and awesome-azd metadata, tag validation, cross-posting |
| Session logging | scribe | Automatic -- never needs routing |

## Issue Routing

| Label | Action | Who |
|-------|--------|-----|
| `squad` | Triage: analyze issue, assign `squad:{member}` label | lead |
| `squad:infra` | Infrastructure fixes (Bicep errors, deployment failures) | infra |
| `squad:security` | Security findings, credential leaks, RBAC issues | security |
| `squad:app` | Application code bugs, SDK issues, test failures | app |
| `squad:azd` | azure.yaml issues, devcontainer problems, hook failures | azd |
| `squad:docs` | Documentation gaps, README updates, diagram fixes | docs |
| `squad:validator` | Validation failures, Template Doctor findings | validator |
| `squad:foundry` | AI model deployment issues, deprecation updates | foundry |
| `squad:gallery` | Gallery metadata issues, tag validation, submission prep | gallery |

## 7-Phase Workflow

When creating a new template, the squad follows this sequence:

1. **Scenario Analysis** -- @lead analyzes requirements, creates template specification
2. **Infrastructure Generation** -- @infra writes Bicep, @security reviews
3. **Application Code** -- @app writes source code, Docker, tests
4. **AZD Integration** -- @azd creates azure.yaml, devcontainer, workflows
5. **Documentation** -- @docs writes README, guides, architecture diagram
6. **Validation** -- @validator runs full Template Doctor suite, squad iterates on failures
7. **Gallery Preparation** -- @gallery creates metadata for target gallery(ies)

Phases 2-4 can run in parallel. Phase 5 can start once phases 2-4 have initial output. Phase 6 validates everything. Phase 7 is the final step.

## Rules

1. **Eager by default** -- spawn all agents who could usefully start work, including anticipatory downstream work.
2. **Scribe always runs** after substantial work, always as `mode: "background"`. Never blocks.
3. **Quick facts -> coordinator answers directly.** Don't spawn an agent for "what port does the server run on?"
4. **When two agents could handle it**, pick the one whose domain is the primary concern.
5. **"Team, ..." -> fan-out.** Spawn all relevant agents in parallel as `mode: "background"`.
6. **Anticipate downstream work.** If infrastructure is being built, spawn @security to start reviewing simultaneously.
7. **Issue-labeled work** -- when a `squad:{member}` label is applied to an issue, route to that member.
8. **Validation failures route to the responsible agent** -- Bicep issues go to @infra, credential findings go to @security, README issues go to @docs.
9. **@foundry only activates in --ai or --foundry mode.** For non-AI templates, skip AI-related routing entirely.
