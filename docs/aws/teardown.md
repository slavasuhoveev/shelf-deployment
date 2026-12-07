# AWS dev teardown runbook

Use this sequence only for an explicitly authorized teardown of the intended
dev account, cluster, and Terraform state. The domain, delegated public hosted
zone, and independently managed [state bucket](remote-state.md) are intended
to persist.

1. **Prepare recovery.** Stop or schedule writes, back up the application
   databases, and verify how to restore them. Choose which manual snapshots
   or retained automated backups to keep, for how long, and who owns them.
   The current config sets `skip_final_snapshot=true` and disables RDS
   deletion protection. Take and verify a manual snapshot before deleting
   the instance if retention is required, or explicitly review and implement
   a final-snapshot configuration change before destroying.
2. **Remove application aliases first.** If enabled, record `enable_dns=false`
   in dev tfvars, review the plan, and apply while the ALB is still available.
   Confirm only the intended app aliases were removed in that step. Keep the
   zone and respect DNS caching. See [DNS lifecycle](dns.md).
3. **Stop application reconciliation for resources being removed.** Freeze
   deployment syncs and any automation that can recreate the app manifests.
   Dev sync is manual. Coordinate how to remove the Ingress and other
   cloud-resource-generating objects, through approved GitOps deletion or
   explicit cluster operations. Keep the AWS Load Balancer Controller and
   any other relevant cloud controllers alive until cleanup is complete.
4. **Remove Kubernetes-owned cloud resources.** Delete the Ingress, any
   LoadBalancer Services, and other cloud-resource-generating objects in
   scope while their controllers can clear finalizers. Decide whether to
   retain storage first and respect volume reclaim policies. Verify in AWS
   that the ALB, target groups, controller-created security groups, and
   other expected resources have been removed. Investigate stuck finalizers
   before removing controllers or EKS.
5. **Plan and destroy dev infrastructure.** From the repository root, inspect
   `terraform -chdir=terraform/aws/environments/dev plan -destroy` and
   confirm the plan preserves independent resources. For execution, save a
   reviewed destroy plan securely with `plan -destroy -out` and apply that
   plan from the dev root after approval. Do not target the bootstrap root.
   Use `terraform -chdir=terraform/aws/environments/dev state list` to
   inspect any remaining resource addresses.
6. **Audit AWS after teardown.** Confirm the expected state result and
   independently inventory EKS, ALBs and target groups, EC2 instances and
   EBS volumes/snapshots, RDS instances and backups, EIPs/public IPv4,
   NAT Gateways, VPC and ENIs, ACM certificates and DNS records, Secrets
   Manager, and log groups as applicable. Check retained domain/zone, state
   bucket and old object versions, and intentional backups. Continue the
   [billing audit](costs.md#verification-checklist) until usage records
   reflect the expected retained footprint.

An empty Terraform state only accounts for objects Terraform tracked in that
root. Billing and resource inventory are separate checks.
