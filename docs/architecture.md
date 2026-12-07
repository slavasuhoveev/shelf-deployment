# Deployment architecture

Service CI tests and builds application code outside this repository. It
publishes images to GHCR. This repository selects the images and defines the
infrastructure and Kubernetes configuration needed to run them. Together,
service source, image tags, Helm values, and Terraform make deployments
traceable to Git.

| Owner | Responsibility |
| --- | --- |
| Service repositories and GitHub Actions | Source, tests, image builds, and publication |
| Git and GHCR | Deployment configuration and commit-SHA-tagged service images |
| Make and Helm | Direct release management in local Minikube |
| Argo CD and Helm | Render and reconcile cloud Kubernetes desired state from Git |
| Kubernetes | Run workloads and reconcile Deployments, Services, Jobs, and Ingress |
| Terraform | Manage declared AWS infrastructure and service DNS records |
| AWS Load Balancer Controller | Reconcile Ingress into ALBs, listeners, target groups, and related resources |
| Route 53 | Resolve application hostnames to the published endpoint |

## Control path and request path

In dev, Argo CD reads Git, renders the chart and dev values, and applies the
result to the Kubernetes API. The AWS Load Balancer Controller watches that
API. It reads Ingress rules, the referenced Services and their endpoints, then
configures the AWS load balancer and registers targets. Terraform looks up the
resulting load balancer to manage the Route 53 aliases. Keep lifecycle ownership
of the ALB and target groups with the controller.

Clients resolve a hostname through DNS before opening an HTTPS connection to
the ALB. The [dev values](../environments/dev/values.yaml) specify IP targets.
The ALB terminates TLS and forwards each host's traffic directly to the
registered Pod IP and port. The Service describes the backend for the
controller. The load balancer controller participates in configuration, while
the ALB handles requests.

Locally, Make invokes Helm against Minikube. The chart disables Ingress with the
local override, and kubectl forwards local ports to the application Services.
Local PostgreSQL runs inside Minikube. Dev workloads use Amazon RDS.

## Operational principles

Use immutable commit SHA tags for cloud service releases. Review Terraform
plans and Argo CD diffs before applying or syncing. Reconcile any emergency live
change back into Git. Review destructive operations and verify the results in
the owning system. Keep [secrets](security.md) out of Git.

See [local development](local-development.md), [GitOps](gitops.md), and
[AWS architecture](aws/architecture.md) for the environment-specific workflows.
