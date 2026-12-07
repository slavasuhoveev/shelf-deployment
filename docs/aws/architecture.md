# AWS dev architecture

This describes the [dev Terraform root](../../terraform/aws/environments/dev/)
and its Helm integration. The refactored environment has passed local
formatting and validation checks. It awaits a deployment and end-to-end test.
See [deployment](deployment.md) for the sequence and [Terraform](terraform.md)
for module wiring.

## Network and compute

The VPC in `eu-central-1` uses `10.0.0.0/16` across two Availability Zones.

| Zone | Public subnet | Private subnet |
| --- | --- | --- |
| `eu-central-1a` | `10.0.0.0/20` | `10.0.128.0/20` |
| `eu-central-1b` | `10.0.16.0/20` | `10.0.144.0/20` |

The public subnets auto-assign IPv4 addresses, carry `kubernetes.io/role/elb=1`
for ALB subnet discovery, and share an internet-gateway default route. The two
private route tables have VPC-local routing only. The configuration omits a NAT
Gateway. Public managed workers get outbound connectivity through the internet
gateway and incur applicable public IPv4 costs.

EKS runs the control plane as an AWS-managed service. Its cluster network
interfaces use the private subnets. The API has a private endpoint and a public
endpoint restricted by the configured CIDRs. The managed node group spans the
public subnets and specifies two On-Demand `t3.medium` AL2023 x86-64 workers
(minimum, maximum, and desired size all two) with 20 GiB root disks. CoreDNS,
kube-proxy, VPC CNI, and the Pod Identity Agent are EKS add-ons.
See [AWS security](security.md) for role and endpoint details.

## Data, certificates, and ingress

RDS PostgreSQL is configured with engine version `17.11`, instance class
`db.t4g.micro`, 20 GiB of encrypted gp3 storage, Single-AZ deployment, and
one day of backup retention. The subnet group spans the two private subnets.
The instance has no public access and its security group allows TCP 5432 from
the EKS cluster security group. RDS manages the master password in Secrets
Manager.

Terraform manages VPC networking, EKS, IAM, RDS, the ACM certificate and its
validation record, and optional Route 53 aliases. The hosted zone is an
external dependency. Argo CD and the AWS Load Balancer Controller are installed
separately. The controller owns the internet-facing ALB and its target groups.
The Ingress uses HTTPS and registers pod IP targets. See the
[control and request paths](../architecture.md#control-path-and-request-path)
and [DNS lifecycle](dns.md).
