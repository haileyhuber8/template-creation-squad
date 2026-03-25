# Template Doctor Integration

The Template Creation Squad uses Template Doctor as its primary validation gate. Every template must pass Template Doctor checks before being considered ready for gallery submission.

## Integration Approach

The squad encodes Template Doctor's validation rules directly into the **validator** agent's charter, enabling offline validation during template creation. For full automated validation, the squad can also call the Template Doctor API.

### Offline Validation (Charter-Based)

The validator agent knows all 30+ Template Doctor checks across 6 categories:

1. **Repository Management** -- README.md, SECURITY.md, CONTRIBUTING.md, CODE_OF_CONDUCT.md, LICENSE, .gitignore, default branch
2. **Functional Requirements** -- azure.yaml, services defined, infra/ directory, architecture diagram
3. **Deployment** -- azd up/down, lifecycle hooks, .env.example, GitHub Actions workflow
4. **Security** -- Managed identity, hardcoded credentials, Key Vault, OSSF score, PSRule
5. **Testing** -- Unit tests, build success, Docker build, coverage
6. **AI** -- Deprecated model detection, AI SDK versions

### Online Validation (API-Based)

Template Doctor exposes a REST API for automated validation:

```
POST /api/v4/validate-template
Authorization: Bearer <github_token>
Content-Type: application/json

{
  "repoUrl": "https://github.com/owner/template-repo",
  "ruleset": "dod"
}
```

**Rulesets available:**
- `dod` -- Strictest (Department of Defense). Requires all files, security best practices, managed identity preference.
- `docs` -- Documentation-focused. Default branch must be "main", OSSF >= 6.0.
- `partner` -- Flexible partner requirements.

### microsoft/template-validation-action

For CI/CD integration, templates use the GitHub Action:

```yaml
- uses: microsoft/template-validation-action@Latest
  with:
    validateAzd: true           # Run full azd up deployment test
    useDevContainer: true       # Use dev containers for isolation (Linux only)
    securityAction: true        # PSRule security scanning (Ubuntu only)
```

## Validation Workflow in Squad

1. @validator runs charter-based checks on generated files
2. If any check fails, @validator routes to responsible agent:
   - Bicep issues -> @infra
   - Credential findings -> @security
   - README issues -> @docs
   - azure.yaml issues -> @azd
3. Responsible agent fixes the issue
4. @validator re-validates
5. Loop until CONFORMING
6. Template is ready for gallery submission

## Template Doctor Check IDs

Key check IDs that commonly fail:

| Check ID | Category | Description |
|----------|----------|-------------|
| readme_exists | Repository | README.md must exist |
| readme_h2_tag | Repository | README must have required H2 sections |
| security_md | Repository | SECURITY.md must exist |
| azure_yaml | Functional | azure.yaml must exist with services |
| managed_identity | Security | Bicep must use managed identity |
| insecure_auth | Security | No connection strings/access keys |
| anonymous_access | Security | No resources with anonymous access |
| deprecated_models | AI | No deprecated AI models |
| ossf_score | Security | OpenSSF Scorecard >= 6.0 |
