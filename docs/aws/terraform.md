# AWS Terraform configuration

Use the [dev root](../../terraform/aws/environments/dev/) for the environment
and the independent [bootstrap root](../../terraform/aws/bootstrap/) for the
[state bucket](remote-state.md). Terraform loads the `.tf` files in each
directory as one module. Dev requires Terraform `>= 1.16.0`. Both roots
constrain the AWS provider to `~> 6.0` and lock independently to 6.62.0 for
dev and 6.75.0 for bootstrap in the current tree.

## Module interfaces

The [dev composition](../../terraform/aws/environments/dev/main.tf) passes
networking and IAM results into EKS, then uses EKS and networking results for
RDS. The project and environment inputs determine common names and provider
default tags. Some IAM role names use a fixed Shelful prefix. Preserve
functional public subnet tags through naming changes.

| Module | Inputs and outputs used by the design |
| --- | --- |
| [networking](../../terraform/aws/modules/networking/) | Takes VPC/subnet CIDRs, zones, and naming inputs. Exposes VPC ID and public/private subnet IDs. |
| [iam](../../terraform/aws/modules/iam/) | Takes naming inputs and exposes the cluster, worker, VPC CNI, and load balancer controller role ARNs. |
| [eks](../../terraform/aws/modules/eks/) | Takes subnet IDs, role ARNs, public API CIDRs, Kubernetes version, and worker sizing. Exposes cluster name and cluster SG ID. |
| [rds](../../terraform/aws/modules/rds/) | Takes VPC/private subnet IDs, cluster SG, engine and sizing settings, backup retention, and master username. Exposes address, port, endpoint, and master Secret ARN within the module. |
| [acm](../../terraform/aws/modules/acm/) | Takes dev domain and public hosted zone ID. Exposes the validated certificate ARN within the module. |
| [dns](../../terraform/aws/modules/dns/) | Takes hosted zone ID, names, and EKS cluster name. Looks up the controller-created load balancer and exposes alias names and load balancer DNS name within the module. |

Subnet outputs wait on route table associations, including the internet route
for public subnets. IAM role outputs wait on policy attachments. The worker
group waits for the VPC CNI identity association, and CoreDNS waits for the
worker group. RDS address and endpoint outputs depend on the database ingress
rule. These dependencies order the Terraform graph. Confirm service readiness,
credential use, and data paths separately during deployment.

## Validate and change

From the repository root, use initialized roots and the pinned providers for
offline validation.

```bash
terraform fmt -check -recursive terraform/aws
terraform -chdir=terraform/aws/bootstrap validate
terraform -chdir=terraform/aws/environments/dev validate
```

First-time local provider installation for validation can use
`terraform -chdir=terraform/aws/environments/dev init -backend=false -lockfile=readonly`
and the same command with the bootstrap path. This can download providers.
Initialize the actual backend separately before planning. `make tf-check`
checks the dev root by default. See the
[Terraform target scope](../commands.md#terraform-target-scope).

For authorized infrastructure work, format and validate, run `terraform plan`
from the intended root, review changes against Git and real resources, and
apply the reviewed plan. Store any saved plans securely outside Git. Investigate
unexpected drift before applying. Reconcile any emergency console change in
configuration after reviewing actual state. See the
[deployment](deployment.md) and [teardown](teardown.md) runbooks.

## Adoption history

Project history records that the first AWS dev environment was created
manually, adopted into Terraform, then removed to limit costs. The domain and
public hosted zone were intended to be preserved. The history does not
establish the current account inventory. Before a deployment, verify the
selected state, AWS account, and external dependencies.

For any future authorized adoption, model the resource, import it at the
correct resource address, and review each plan until a no-change plan
confirms the intended adoption. Pause if the move from the old root to
module addresses would recreate or delete resources. Review explicit state
address moves or imports if needed, with a secure backup and exclusive access
to the selected state.
