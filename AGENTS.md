# Engineering Instructions
## Architecture
- The engineering core must operate without AI.
- AI integrations must remain optional and independently deployable.
- Keep platform-specific logic behind explicit interfaces.
- Prefer native platform capabilities where sufficient.
- Do not introduce dependencies without demonstrated need.
## Implementation
- Preserve backward compatibility of versioned contracts.
- Validate inputs before executing operations.
- Keep configuration separate from implementation.
- Use structured, machine-readable outputs.
- Distinguish accepted operations from verified outcomes.
- Preserve idempotency and recoverability.
## Security
- Never commit secrets or credentials.
- Never expose secrets in logs or execution evidence.
- Do not bypass authorization or quality gates.
- Do not weaken acceptance criteria to achieve successful tests.
- Require explicit authorization for production changes.
## Validation
- Validate changes independently of their author.
- Use actual execution evidence instead of assumptions.
- Document architectural decisions and known limitations.
- Do not claim successful execution without verification.
- ## Documentation
- Keep the README focused on onboarding and navigation.
- Document component responsibilities and architecture
 under docs/architecture/.
- Document known limitations alongside implemented
 capabilities.
- Update documentation when behaviour changes.
- Avoid redundant implementation comments.
- Distinguish implemented, validated and planned behaviour.