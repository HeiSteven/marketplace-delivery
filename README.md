# Marketplace Delivery
Reusable engineering capabilities for service delivery,
provider orchestration, lifecycle management and migration.
## Architecture Principles
- Environment Independence
- Portability by Design
- Native First
- Explicit and Versioned Contracts
- Deterministic Controls
- Structured Execution Evidence
- AI Optionality
- Model and Agent Independence
- Incremental Engineering
## Configuration
| Variable | Type |
|---|---|
| CS_API | Environment Variable |
| CS_RESOURCE_GROUP_ID | Environment Variable |
| CS_TOKEN | Secret |
## Capabilities
| Operation | Implementation |
|---|---|
| Provider Read | scripts/get-provider.sh |
## Usage
bash scripts/get-provider.sh keycload v0
## Architecture Documentation
- [Delivery Runner](docs/architecture/delivery-runner.md)
## Engineering Contracts
- [Action Contract](contracts/action.schema.json)
- [Evidence Contract](contracts/evidence.schema.json)
## Agent Integration
Repository-level engineering instructions are defined
in [AGENTS.md](AGENTS.md).
The engineering core operates independently of
AI models, agents and agent frameworks.