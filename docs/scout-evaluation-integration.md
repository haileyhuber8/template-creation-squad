# Scout Evaluation Integration

The Template Creation Squad uses Scout for post-creation experience evaluation. After the squad generates a template, Scout runs a structured 5-phase evaluation to assess the developer onboarding experience.

## What Scout Evaluates

Scout tests the template from a developer's perspective:

1. **Architecture Phase** -- Understands the template structure, services, and data flow
2. **Walkthrough Phase** -- Follows the README getting-started guide step by step
3. **Research Phase** -- Checks documentation completeness, error handling, troubleshooting
4. **Data Analysis Phase** -- Analyzes deployment success rates, provisioning errors (if data available)
5. **Report Phase** -- Produces prioritized recommendations (P0-P3) with evidence

## Integration Points

### Post-Creation Evaluation

After the squad generates a template and the validator confirms it passes Template Doctor checks, Scout evaluates the end-to-end experience:

```
Squad generates template
    |
    v
@validator confirms CONFORMING
    |
    v
Scout 5-phase evaluation
    |
    v
Recommendations fed back to squad for iteration
```

### Evaluation Primitives Scored

Scout scores templates on these experience primitives:

| Primitive | What It Measures |
|-----------|-----------------|
| Discoverability | Can developers find what they need in the README? |
| Error Recovery | Are error messages helpful? Is troubleshooting documented? |
| Progressive Disclosure | Is complexity introduced gradually? |
| Time to First Success | How quickly can a developer run `azd up` successfully? |
| Conceptual Integrity | Does the template architecture make sense as a whole? |

### Feedback Loop

Scout recommendations route back to squad agents:

| Scout Finding | Routes To |
|--------------|-----------|
| README unclear or missing steps | @docs |
| Deployment fails with unhelpful error | @infra + @azd |
| Security configuration confusing | @security + @docs |
| AI model setup underdocumented | @foundry + @docs |
| Gallery metadata incomplete | @gallery |

## Running Scout Evaluation

From the e2e-evaluations-squad or scout project:

```bash
# Evaluate a generated template
@scout, evaluate the developer experience of the template at ./output/rag-chat-python

# Specify experience type
@scout, run a CLI experience evaluation for azd template setup
```

## Complementary Tools

| Tool | Purpose | When Used |
|------|---------|-----------|
| **Scout** | Full experience evaluation (5 phases) | After template passes validation |
| **Sensei** | Skill compliance scoring | If template includes Copilot Skills |
| **Waza** | Skill trigger accuracy testing | If template includes Copilot Skills |
| **Beacon** | Product knowledge injection | During scenario design (informs service selection) |
