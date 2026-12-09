# Delivery Runner
## Purpose
The Delivery Runner coordinates engineering actions
independently of the underlying runtime lifecycle.
It separates action submission, execution, validation
and observation.
The runner does not require an AI system. Human engineers
and authorized automation can consume the same engineering
capabilities through versioned contracts.
## Responsibilities
| Component | Responsibility |
|---|---|
| ci.dev.yml | Runtime configuration and secret injection |
| delivery-runner.sh | Action orchestration and state transitions |
| create-workspace.sh | Codesphere workspace provisioning |
| wait-for-workspace.sh | Workspace readiness validation |
| verify-workspace-commit.sh | Git commit integrity validation |
| inspect-workspace.sh | Diagnostic workspace inspection |
Platform-specific API interactions remain within the
individual execution scripts.
## Execution Lifecycle
1. Receive an Action Contract.
2. Claim the action before execution.
3. Request workspace provisioning.
4. Persist the accepted operation.
5. Validate workspace readiness.
6. Verify the actual Git commit.
7. Update Execution Evidence.
An accepted API request does not establish a successful
engineering outcome.
Success requires independent verification of the
requested state.
## State Management
Execution state is persisted outside the versioned
repository contents.
| State | Behaviour |
|---|---|
| Action without claim | Begin execution |
| Claim without evidence | Prevent automatic re-execution |
| accepted | Resume validation |
| succeeded | No further execution |
| failed | No automatic retry |
Evidence files are replaced atomically to prevent
consumers from reading incomplete results.
## Security Boundary
Credentials are injected by the runtime through the
Codesphere Vault.
Secrets must never appear in action contracts,
execution evidence or repository contents.
The file-based inbox is not an authorization boundary.
## Architecture Decisions
- Separate runtime lifecycle from action lifecycle.
- Separate desired state from observed state.
- Prefer deterministic validation over assumptions.
- Preserve immutable Git references.
- Prevent uncontrolled repetition of side effects.
- Keep orchestration independent of AI providers.
- Introduce additional infrastructure only when required.
## Current Limitations
- File-based persistence.
- Single-runner execution model.
- Partial input validation.
- No dedicated authorization layer.
- No automated reconciliation of ambiguous API outcomes.
- No complete idempotency guarantee.
- Workspace readiness does not establish application health.
- Incomplete structured failure evidence.
## Evolution
Future iterations may introduce persistent execution
storage, additional platform adapters, capability
discovery and standardized engineering interfaces.
Agentic engineering remains an optional consumer
of these capabilities, never a runtime dependency.