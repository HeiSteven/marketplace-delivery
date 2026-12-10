# Engineering Instructions
## Architecture
Marketplace Delivery is the central engineering and orchestration
repository for the SWEC service portfolio on Codesphere.
- Prefer native platform capabilities over custom implementations.
- Keep the engineering core fully operational without AI.
- Keep application-specific implementations in service repositories.
- Centralize marketplace provider definitions in catalog/.
- Maintain independent service lifecycles.
- Use Git as the source of truth for declarative configuration.
- Separate capability execution from workflow orchestration.
- Preserve infrastructure portability and operational independence.
- Introduce capabilities only when supported by a defined use case.
- Avoid redundant implementations and unnecessary abstractions.
## Implementation
- Implement small, reusable and independently executable capabilities.
- Separate platform-specific API communication from orchestration logic.
- Define explicit contracts for operation inputs and outputs.
- Register executable operations explicitly in the dispatcher.
- Keep environment restrictions outside shared contracts.
- Preserve immutable release references.
- Prefer deterministic and reproducible execution.
- Ensure idempotency wherever technically possible.
- Reconcile observed state before retrying mutating operations.
- Define failure and recovery semantics for mutating operations.
- Persist structured execution evidence.
- Avoid temporary implementations and unused legacy components.
- Keep code comments concise and focused on non-obvious decisions.
## Security
- Use approved secret management mechanisms.
- Never hardcode credentials, tokens or secrets.
- Never expose secrets through logs, evidence or repository content.
- Apply least privilege to all execution identities.
- Separate authentication, authorization and execution.
- Validate authorization before performing privileged operations.
- Restrict capability output to approved operational data.
- Never persist raw API responses without explicit review.
- Prevent unauthorized or uncontrolled external data transfer.
## Validation
- Validate actions and evidence against their respective schemas.
- Verify request identity and target environment before execution.
- Validate preconditions before executing mutating operations.
- Verify observed state against the expected result.
- Never equate infrastructure readiness with application readiness.
- Validate service dependencies and integrations independently.
- Verify immutable release references.
- Test failure, recovery and restart behavior.
- Prevent repeated execution of completed actions.
- Require explicit quality gates for release promotion.
- Do not claim successful validation without supporting evidence.
## Agentic Engineering
- Keep AI integration optional and independently deployable.
- Maintain structured and versioned engineering context.
- Allow agents to analyze state, propose changes and invoke
 authorized capabilities through defined contracts.
- Keep deterministic policies and quality gates authoritative.
- Prevent agents from bypassing admission, authorization
 or validation mechanisms.
- Apply the same execution controls to human and agentic actors.
- Preserve traceability of decisions, actions and outcomes.
- Do not introduce model-specific dependencies into the core.
## Customer Sovereignty
- Preserve customer control over service selection,
 integrations, configuration and deployment targets.
- Support independent services and integrated environments.
- Keep preconfigured integrations and customer golden paths optional.
- Avoid unnecessary restrictions on customer-defined workflows.
- Minimize required manual configuration through automation.
- Preserve interoperability, reversibility and portability.
- Avoid mandatory dependencies on external AI services.
## Documentation
- Use English for code and technical documentation.
- Use README.md for repository orientation and navigation.
- Maintain architecture documentation under docs/architecture/.
- Document capability responsibilities, contracts and failure behavior.
- Document architectural decisions and their rationale.
- Document known limitations and operational assumptions.
- Distinguish planned, implemented and validated capabilities.
- Update documentation whenever architectural or operational
 behavior changes.
- Avoid duplicating documentation within source code.
- Keep documentation consistent with the actual implementation.
- Maintain documentation as reliable engineering context
 for both human and agentic actors.