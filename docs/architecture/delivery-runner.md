# Delivery Runner
## Responsibility
The Delivery Runner executes explicitly registered capabilities
through versioned action and evidence contracts.
It does not contain service-specific business logic or determine
the sequence of operations within engineering workflows.
## Execution Lifecycle
1. Discover action request.
2. Validate the action contract.
3. Verify request identity.
4. Verify target environment.
5. Check existing execution evidence.
6. Persist accepted evidence.
7. Dispatch the registered capability.
8. Validate the capability output.
9. Persist terminal execution evidence.
## Capability Separation
Provider capabilities manage marketplace provider state.
Workspace capabilities manage and inspect platform workspaces.
Future instance capabilities will manage marketplace service instances.
## State Model
accepted:
   Action admitted for execution.
succeeded:
   Capability completed successfully.
failed:
   Capability execution failed.
Rejected actions are recorded separately and are not dispatched.
## Execution Guarantees
- Exclusive runner execution within the shared filesystem.
- Explicit operation dispatch.
- Atomic evidence replacement.
- Schema-validated execution evidence.
- Completed actions are not executed again while evidence exists.
- Interrupted read operations may be repeated.
## Security
API credentials are injected through Codesphere Vault.
Capability output must be restricted to approved operational data.
Raw API responses must not be persisted without explicit review.
## Current Limitations
- Filesystem-based execution state.
- Single-runner execution model.
- No independent caller authorization boundary.
- No durable distributed state management.
- No reconciliation strategy for interrupted mutating operations.
Mutating capabilities require explicit recovery and reconciliation
semantics before admission.
## Supported Operations
| Operation | Handler |
|---|---|
| provider.read | scripts/providers/read-provider.sh |
Additional capabilities must define their input contract,
output semantics and failure behavior before registration.