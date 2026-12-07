# AWS dev costs

The design-level cost review is complete for the configured
[eu-central-1 dev environment](architecture.md). The refactored environment
still needs its first live deployment and billing verification. The rates
below are public AWS list prices verified on 8 December 2026. Example
calculations use 730 hours and exclude taxes, credits, discounts, and all
other charges. Get the remaining regional rates from AWS before provisioning.

## Verified rates and idle costs

| Meter | Verified AWS list price (USD) | Example for 730 hours |
| --- | --- | --- |
| EKS Standard Support | $0.10 per cluster-hour | $73.00 for one cluster |
| EKS Extended Support | $0.60 per cluster-hour | $438.00 for one cluster |
| Public IPv4, in use or idle | $0.005 per address-hour | $3.65 per address, or $7.30 for two worker addresses |

Sources for the table are [Amazon EKS pricing](https://aws.amazon.com/eks/pricing/)
and [Amazon VPC pricing](https://aws.amazon.com/vpc/pricing/).

The EKS module sets `upgrade_policy.support_type = "STANDARD"`. This avoids
the $0.50 per cluster-hour Extended Support premium ($365 across the example
730 hours). EKS automatically upgrades the control plane when its version
leaves Standard Support. Plan version and add-on upgrades before that point
and reconcile the configured versions with the cluster.
[AWS EKS upgrade policy](https://docs.aws.amazon.com/eks/latest/userguide/view-upgrade-policy.html)

An idle environment still incurs EKS control plane charges, both running
workers' compute charges, their provisioned EBS storage and public IPv4,
the ALB's running charge and its public IPv4, and RDS compute and storage.
Any metered ALB usage, stored secrets, hosted zone, and retained storage add
to that baseline. Scaling application replicas to zero leaves the cluster and
its supporting resources in place. The worker group is currently fixed at
two nodes. The IPv4 example counts workers only. Verify the actual ALB address
count and address-hours separately.
[EC2 pricing](https://aws.amazon.com/ec2/pricing/on-demand/),
[ALB pricing](https://aws.amazon.com/elasticloadbalancing/pricing/),
[RDS pricing](https://aws.amazon.com/rds/postgresql/pricing/)

Stopping RDS during an authorized pause suspends DB instance-hour charges.
Storage, backups, and other retained resources can still incur charges. RDS
automatically restarts the instance after seven consecutive days, so a stop
is only a short-term measure.
[AWS RDS stop behavior](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_StopInstance.html)

## What AWS bills

| Component | What to include in an estimate or billing review |
| --- | --- |
| EKS | Control plane hours and support tier. Budget worker resources separately. [EKS pricing](https://aws.amazon.com/eks/pricing/) |
| EC2 workers and EBS | Two On-Demand `t3.medium` workers with 20 GiB root volumes each. Include provisioned storage for any retained or unattached volumes and snapshots. Check surplus CPU credits if the workers run in Unlimited mode. [EC2 pricing](https://aws.amazon.com/ec2/pricing/on-demand/), [EBS pricing](https://aws.amazon.com/ebs/pricing/) |
| Public IPv4 and ALB | The public workers and internet-facing ALB use public IPv4. The ALB adds running hours and load balancer capacity units (LCUs), which reflect dimensions including connections, processed bytes, and rule evaluations. Check for separately retained idle Elastic IPs. [VPC pricing](https://aws.amazon.com/vpc/pricing/), [ALB pricing](https://aws.amazon.com/elasticloadbalancing/pricing/) |
| RDS PostgreSQL | One private Single-AZ `db.t4g.micro` with 20 GiB encrypted gp3 and one day of automated backup retention. Include compute, provisioned storage, surplus T4g CPU credits, and chargeable backup storage or retained snapshots. Check engine support and any paid database monitoring features before enabling or relying on them. [RDS PostgreSQL pricing](https://aws.amazon.com/rds/postgresql/pricing/), [CloudWatch pricing](https://aws.amazon.com/cloudwatch/pricing/) |
| Secrets Manager | RDS manages its master credentials in Secrets Manager. Include the stored secret and API requests, plus any application secrets separately stored there in the future. [Secrets Manager pricing](https://aws.amazon.com/secrets-manager/pricing/) |
| DNS and registration | The Route 53 public hosted zone has a recurring charge. Ordinary DNS queries, including validation record lookups, can be billed. Qualifying A/AAAA alias queries to ELB are free of Route 53 query charges. Include domain renewal with the registrar even when dev is down. [Route 53 pricing](https://aws.amazon.com/route53/pricing/) |
| Terraform state bucket | Count S3 storage for current and noncurrent object versions, state and lock requests, and any billable transfers. The bootstrap bucket is separate from dev and is versioned. [S3 pricing](https://aws.amazon.com/s3/pricing/) |
| Data transfer and logs | Estimate internet egress and applicable cross-AZ traffic, including worker-to-database and load balancer traffic where charged. Include any enabled CloudWatch log ingestion, retention, queries, and paid metrics. Logs and snapshots can persist after the service that created them is removed. [EC2 data transfer](https://aws.amazon.com/ec2/pricing/on-demand/), [ALB pricing](https://aws.amazon.com/elasticloadbalancing/pricing/), [CloudWatch pricing](https://aws.amazon.com/cloudwatch/pricing/) |

### Components with no separate charge in this design

- The VPC, subnets, route tables and associations, security groups and rules,
  internet gateway, and RDS subnet group have no separate hourly charge.
  Public addresses, associated services, and eligible traffic still have
  their own meters. [VPC FAQ](https://aws.amazon.com/vpc/faqs/),
  [Internet gateway pricing](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html),
  [RDS PostgreSQL pricing](https://aws.amazon.com/rds/postgresql/pricing/)
- IAM roles, policies, and attachments have no standalone IAM charge. The
  public ACM certificate used by the ALB has no additional certificate
  charge. The associated ALB and Route 53 hosted zone are billed separately.
  [IAM FAQ](https://aws.amazon.com/iam/faqs/),
  [ACM pricing](https://aws.amazon.com/certificate-manager/pricing/)

## Cost choices and trade-offs

| Configured choice | Cost effect and trade-off |
| --- | --- |
| Public workers, private database, no NAT Gateway | The workers use the internet gateway for outbound connectivity, avoiding NAT Gateway hourly and processing charges. Public worker IPv4 charges and security-group review remain. The private RDS instance has no public IPv4 and private subnets have only VPC-local routing. [VPC pricing](https://aws.amazon.com/vpc/pricing/) |
| One Ingress for three service hostnames | The dev chart uses one internet-facing ALB for frontend, auth, and API host routing. This shares one load balancer's base cost across the services and gives them a shared ingress dependency. The ALB can bill before DNS aliases are published. [Dev chart values](../../environments/dev/values.yaml), [ALB pricing](https://aws.amazon.com/elasticloadbalancing/pricing/) |
| Two fixed-size On-Demand workers | Avoids Spot interruptions and gives dev room across two public subnets. Both nodes bill when idle and the fixed desired capacity prevents savings from scaling workloads alone. [EC2 pricing](https://aws.amazon.com/ec2/pricing/on-demand/) |
| Small Single-AZ database with short backup retention | Limits the compute, storage, and backup footprint. Single-AZ gives up Multi-AZ failover, burstable CPU can add credit charges, and one day of automated retention limits the restore window. Review backup and restore needs before teardown. [RDS PostgreSQL pricing](https://aws.amazon.com/rds/postgresql/pricing/) |
| Standard EKS support and independently managed DNS and state | Standard Support avoids the extended-tier premium and requires keeping the cluster current. Keeping domain, hosted zone, and state independent lets the team rebuild dev without carrying its runtime costs between sessions. [EKS pricing](https://aws.amazon.com/eks/pricing/), [Remote state](remote-state.md) |

### Potential savings to verify

- **Spot workers.** Compare current Spot and On-Demand rates in the intended
  Availability Zones and consider Spot for interruption-tolerant workloads.
  Diversify eligible instance types and keep enough On-Demand capacity for
  workloads that need continuity. Validate rescheduling, pod disruption, and
  migration recovery. The savings apply to worker compute and depend on
  capacity, interruption frequency, and CPU credit charges.
  [EC2 Spot pricing](https://aws.amazon.com/ec2/spot/pricing/),
  [EC2 Spot interruptions](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/spot-interruptions.html)
- **One worker for short tests.** Removing one running node can save its
  compute charges. Its address and root volume stop billing when released
  and deleted respectively.
  Estimate compute at the regional rate and confirm that Kubernetes add-ons,
  Argo CD, and Shelful fit with enough headroom for rollouts and migrations.
  One node removes node-level redundancy. EKS, ALB, and RDS retain their
  existing cost meters.
- **Disposable dev.** Use Minikube for daily work and schedule authorized AWS
  test windows that end with [teardown](teardown.md). Deleting the dev
  deployment removes runtime hours once cleanup completes. Budget time for
  re-creating the cluster, restoring data and Secrets, and validating
  controller and DNS behavior. Include any retained snapshots and state
  storage when comparing to an always-on environment.

## Verification checklist

1. **Before any provisioning**, have an authorized operator check AWS Billing
   for available AWS Credits, expiry dates, eligible services and charges,
   and any sharing rules for the deployment account. Verify that account's
   Free Tier plan, eligible services and usage limits, remaining allowances,
   and expiry dates. Confirm that the proposed services are available under
   the plan. Estimate gross charges using `eu-central-1` rates, planned
   hours, address counts, transfer, and retention. Apply only verified credits
   and allowances in any separate net estimate. Review costs uncovered by
   credits or the Free Tier before approving the run.
   [AWS Credits](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/useconsolidatedbilling-credits.html),
   [AWS Free Tier](https://aws.amazon.com/free/),
   [AWS Pricing Calculator](https://calculator.aws/)
2. **Set up billing visibility.** Use AWS Budgets with actual and forecast
   alerts and set an intended teardown time. Budget notifications may be
   delayed. Use Cost Explorer to group costs by service and usage type and
   compare observed amounts with the estimate. Review any optional paid
   reporting, granular data, or API usage before enabling it.
   [AWS Budgets](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-managing-costs.html),
   [Budgets pricing](https://aws.amazon.com/aws-cost-management/aws-budgets/pricing/),
   [Cost Explorer pricing](https://aws.amazon.com/aws-cost-management/aws-cost-explorer/pricing/)
3. **Verify cost allocation.** Terraform's dev provider sets
   `Project=shelful`, `Environment=dev`, and `ManagedBy=Terraform`. The bootstrap
   provider sets `Project=shelful`, `Purpose=TerraformState`, and
   `ManagedBy=Terraform`. Activate the relevant user-defined Cost Allocation
   Tags in Billing before relying on tag filters in Cost Explorer. Check tag
   coverage on controller-created ALBs and worker resources, and review
   untagged usage and shared resources separately.
   [AWS Cost Allocation Tags](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/cost-alloc-tags.html)
4. **During and after the run**, compare actual service and usage-type charges
   with the estimate once billing data arrives. Verify running and retained
   resources against the [teardown inventory](teardown.md). Investigate
   unexpected IPv4, compute, snapshots, secrets, or log charges and document
   any difference before closing live cost validation.

## Intentionally retained after teardown

Preserve the `shelful.club` domain registration and its delegated public Route
53 hosted zone. Domain renewal and hosted zone charges continue independently
of the application aliases. Preserve the independently managed Terraform S3
state bucket and protect the local bootstrap state backup. The S3 bucket can
continue accruing storage and request charges, including storage for
noncurrent versions. See [DNS](dns.md) and [remote state](remote-state.md).

Keep manual snapshots, retained automated backups, or exported data only
according to the teardown retention decision. The dev RDS configuration
sets `skip_final_snapshot=true`, so secure any required recoverable backup
before destruction. Record retained storage, expiry, and ownership and review
ongoing charges after billing data updates. The design-level review did not
access an AWS account or verify what currently exists or is being billed.
