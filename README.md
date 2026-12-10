# Marketplace Delivery
Marketplace Delivery is the central engineering and orchestration
layer for the SWEC service portfolio on Codesphere.
## Purpose
- Marketplace catalog and provider management
- Automated service onboarding and release management
- Service composition and dependency orchestration
- Infrastructure placement and lifecycle management
- Quality gates, monitoring and execution evidence
- Optional agentic engineering
## Architecture
Marketplace Delivery centralizes shared engineering capabilities.
Service repositories remain independently versioned deployment units.
Codesphere-native capabilities are preferred over custom implementations.
Customers retain control over service selection, integration
and configuration.
## Repository Structure
| Directory | Responsibility |
|---|---|
| catalog/ | Marketplace provider definitions |
| contracts/ | Action and evidence contracts |
| scripts/ | Reusable execution capabilities |
| docs/ | Architecture and engineering documentation |
## Implementation Status
Currently implemented:
- Vault-backed API authentication
- Contract-based action admission
- Operation dispatch
- Provider discovery
- Workspace provisioning and verification capabilities
- Structured execution evidence
- Runtime environment validation
within the Codesphere development environment.

Validated:

- Runtime dependency availability
- Action and evidence schema validation
- Environment admission
- Operation dispatch
- Vault-backed provider discovery
- Structured execution evidence
- Invalid contract rejection
- Target environment rejection
- Capability failure handling
- Restart and duplicate execution protection

Workspace capabilities remain available but are not yet registered in the refactored dispatcher.

Mutation operations require additional reconciliation and recovery mechanisms before admission.
## Architecture Documentation
- [Delivery Runner](docs/architecture/delivery-runner.md)
## Design Principles
- Native first
- Independent service lifecycles
- Customer choice
- Declarative configuration
- Deterministic controls
- Evidence-based execution
- AI-independent core
- Infrastructure portability