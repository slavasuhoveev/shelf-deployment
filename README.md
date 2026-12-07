# Shelful Deployment

Deployment configuration for Shelful, a vinyl catalogue project. Each service
repository owns its source, tests, Dockerfiles, and CI. CI publishes images to
GitHub Container Registry (GHCR).

- `shelf-auth` handles authentication and identity in Go.
- `shelf-api` handles catalogue and business logic in FastAPI.
- `shelf-front` provides the Next.js web application.

Git defines the desired state. Terraform manages AWS infrastructure, Argo CD
renders Helm and reconciles cloud Kubernetes workloads, and Kubernetes
controllers manage the AWS resources they create. See the [ownership
model](docs/architecture.md).

## Repository layout

| Path | Contents |
| --- | --- |
| [Makefile](Makefile) | Local workflows and deployment checks |
| [charts/shelf-app/](charts/shelf-app/) and [environments/](environments/) | Helm chart and local/dev values |
| [argocd/](argocd/) | Dev Application and AppProject |
| [terraform/aws/](terraform/aws/) | AWS bootstrap root, dev root, and modules |
| [docs/](docs/) | Development and operations guides |

## Local quick start

Install Docker, kubectl, Helm, Minikube, and Make. Follow the
[local setup](docs/local-development.md#first-run) to prepare the service
images and signing-key Secret, then run `make local`. Open the
frontend at `http://localhost:3000`.

## Documentation

- **Development and delivery** · [Architecture](docs/architecture.md) ·
  [Local development](docs/local-development.md) · [GitOps](docs/gitops.md) ·
  [Helm](docs/helm.md) · [Migrations](docs/database-migrations.md) ·
  [Security](docs/security.md) · [Make commands](docs/commands.md) ·
  [Roadmap](docs/roadmap.md)
- **AWS design** · [Architecture](docs/aws/architecture.md) ·
  [Terraform](docs/aws/terraform.md) · [Remote state](docs/aws/remote-state.md) ·
  [DNS](docs/aws/dns.md) · [Security](docs/aws/security.md) ·
  [Costs](docs/aws/costs.md)
- **AWS operations** · [Deployment](docs/aws/deployment.md) ·
  [Teardown](docs/aws/teardown.md)

The refactored AWS environment awaits its first deployment and end-to-end test.
