# Shelful deployment — repository instructions

## Project context
Shelful is a learning-oriented vinyl catalogue project. `shelf-auth` (Go) owns authentication and identity, `shelf-api` (FastAPI/Python) owns domain logic, and `shelf-front` (Next.js/TypeScript) owns UI. Services have separate repositories and CI pipelines publishing images to GHCR. This repository owns deployment configuration, not application source.

## Engineering conventions
- Git is the desired-state source of truth. Cloud deployments use immutable commit SHA image tags, not `latest`.
- Local development uses Make, Helm and Minikube; cloud workloads use Argo CD and Helm. Terraform owns its cloud resources; Kubernetes controllers own resources they generate (including ALB and target groups).
- Keep AWS and OCI infrastructure separate. AWS is currently a learning/refactoring exercise, not a request to provision resources. OCI is a future implementation.
- Prefer explicit dependencies and module interfaces, least privilege, separate workload/human identities, and reproducible configuration. Do not introduce abstractions without a concrete need.
- Documentation is in English. Use relative Markdown links and distinguish implemented configuration, validated configuration, deployed/tested behavior and future work.
- Inspect the actual working tree before making claims. Preserve existing user edits and do not revert unrelated changes. Never read or reproduce secret values unnecessarily. Never commit credentials, private keys, state or plans.
- Do not run cloud-mutating commands, terraform apply/destroy/import/state mutations, kubectl mutations, Helm installs/upgrades, or Argo CD sync without explicit authorization. Do not commit, push or open PRs unless requested. Do not incur cloud costs. Before any future provisioning, check applicable credits/free-tier allowances and costs.
- For documentation-only tasks, change documentation only. Report inconsistencies and proposed code changes rather than silently fixing infrastructure.
