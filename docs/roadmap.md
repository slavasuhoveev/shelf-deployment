# Deployment roadmap

## Implemented in configuration

AWS now has separate dev and bootstrap roots and six modules. The dev root
restricts public EKS API access and separates the VPC CNI and load balancer
controller identities. Dev specifies resource requests and limits for each
application. The S3 state resources and backend settings are defined. Enabling
the backend and proving a fresh deployment remain future operational work.
See [AWS Terraform](aws/terraform.md) and [remote state](aws/remote-state.md).

## AWS cost review

The [design-level cost audit](aws/costs.md) is complete. It documents the
verified public EKS and IPv4 rates, idle and retained costs, and the trade-offs
in the current design. Before provisioning, verify the account's credits and
Free Tier eligibility and estimate the regional costs for the planned run.
Live validation remains pending. Compare actual usage and charges with the
estimate during the first authorized deployment and after teardown, including
any intentional retention and unexpected recurring charges.

## Fixes before the next rebuild

- Replace the previous RDS hostname and ACM ARN in dev values. Expose the
  module results as root outputs or establish another explicit handoff for
  bootstrapping the chart. Verify the ACM validation record plan and handle
  any pre-existing records. Confirm the ALB lookup selects the correct load
  balancer. See [AWS deployment](aws/deployment.md).
- Verify EKS versions and add-on compatibility, Pod Identity permissions
  during CNI bootstrap, and pod-to-RDS reachability. Audit the load balancer
  controller chart, application version, and IAM policy together.
- Run the first authorized deploy and teardown of the refactored environment,
  and verify restore and cleanup.

## Future improvements

- Consider checking the kubeconfig context in the local mutation guard.
- Add Terraform CI for formatting and validation, then reviewed plans with
  GitHub Actions OIDC where appropriate. Keep manual Argo CD sync until
  rollout and migration behavior are predictable.
- Define a cloud secret-delivery and rotation workflow, split app and
  migration DB roles, and assess an EKS launch template with explicit IMDSv2
  enforcement. Remove the node role's CNI policy only after verified bootstrap.
- Define Argo CD migration hooks and schema sequencing. Add service-specific
  ALB health checks, revisit resource sizing, and assess PodDisruptionBudgets.
- Establish observability, alerting, backup retention and restore tests,
  and environment/account separation. Review least privilege and a
  production-grade network layout.
- Evaluate ExternalDNS ownership before adopting it. Keep AWS and OCI
  implementations separate. OCI is planned and has no implementation here.
