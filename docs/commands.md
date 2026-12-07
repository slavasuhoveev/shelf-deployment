# Make command reference

Run Make from the repository root. `make help` lists the public targets. The
defaults are `ENV=local`, `NAMESPACE=shelf-local`, `RELEASE_NAME=shelf-app`,
`MINIKUBE_PROFILE=minikube`, `TF_DIR=./terraform/aws/environments/dev`, and
`ARGO_APP=shelf-dev`. Verify the active Kubernetes context with `make context`
and the Argo CD CLI session with
`make argo-status` when targeting a live environment. Use serial Make execution
for workflows whose prerequisites must run in order.

| Area | Targets | Behavior |
| --- | --- | --- |
| Minikube | `minikube-start`, `minikube-stop`, `minikube-status`, `minikube-delete` | Manage or inspect the selected profile. Delete removes the local cluster. |
| Local setup | `namespace`, `images-load`, `images-list` | Create the namespace through kubectl, load the selected images, or list matching configured image references in the profile. |
| Local workflows | `local`, `local-up`, `local-update`, `local-down`, `port-forward` | Deploy and forward, deploy only, reload and roll out images, stop the Minikube profile, or forward separately. |
| Helm lifecycle | `install`, `upgrade`, `deploy`, `uninstall`, `helm-status` | Install, upgrade, install-or-upgrade, remove, or inspect a local release. Helm mutations require `ENV=local`. |
| Workload inspection | `status`, `pods`, `pods-watch`, `services`, `jobs`, `pvc`, `context` | Inspect the current context or selected namespace. |
| Logs and rollouts | `logs-auth`, `logs-api`, `logs-front`, `restart`, `restart-auth`, `restart-api`, `restart-front`, `rollout-status` | Follow logs, restart local Deployments, or wait for their rollouts. |
| Migrations | `migrations`, `migration-logs`, `migrations-delete`, `migrations-rerun` | Inspect Jobs or recreate them locally as described in [database migrations](database-migrations.md). |
| Chart checks | `lint`, `template` | Lint or render using the selected `ENV` values. |
| Static checks | `check`, `tf-check`, `tf-fmt-check`, `tf-validate` | Check chart and Terraform together, check Terraform only, or run individual Terraform checks. |
| Terraform tooling | `tf-init`, `tf-fmt`, `tf-plan`, `tf-plan-destroy`, `tf-state` | Initialize, format, plan, preview destruction, or list state addresses. Review the [Terraform workflow](aws/terraform.md) and [backend setup](aws/remote-state.md) first. |
| Argo CD | `argo-status`, `argo-refresh`, `argo-diff` | Get status, refresh desired/live status, and inspect the diff. See [GitOps](gitops.md). |

## Terraform target scope

`make tf-fmt-check` checks the root selected by `TF_DIR` and its descendants.
Use `terraform fmt -check -recursive terraform/aws` to include both roots and
all sibling modules. When setting up S3, use the explicit backend init
command in [remote state](aws/remote-state.md).
