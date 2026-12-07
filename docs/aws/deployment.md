# AWS dev deployment runbook

Use this sequence for a future authorized deployment. The modular configuration
has passed local validation. The first clean plan, deploy, and end-to-end test
are pending.

## Preflight

- Confirm the intended AWS account, temporary credentials, region
  (`eu-central-1`), and permissions for Terraform, Kubernetes administration,
  and the state bucket. Verify public DNS delegation and the existing Route 53
  zone for `shelful.club`. See [AWS security](security.md) and [DNS](dns.md).
- Review the [cost checklist](costs.md), available credits and free-tier
  allowances, and the expected run time before provisioning.
- Put the operator's current public egress CIDR in `eks_public_access_cidrs`
  or arrange access to the private endpoint. Check the configured EKS version
  (`1.36`) and pinned add-ons against EKS availability and compatibility in
  the region. Verify RDS `17.11` is available for the requested instance class.
- Review the live inventory and intended Terraform state for old resources or
  conflicting names. Prepare Helm values for the new RDS endpoint and ACM ARN.
  The [dev values](../../environments/dev/values.yaml) still contain references
  from the earlier environment. Confirm the service SHA-tagged images and
  registry access.

## Provision the foundation

1. Bootstrap the independent S3 bucket and initialize the dev backend
   according to [remote state](remote-state.md). Select the intended state
   before planning.
2. Keep `enable_dns=false` in
   [dev tfvars](../../terraform/aws/environments/dev/terraform.tfvars). Run
   `terraform fmt -check -recursive terraform/aws` and
   `terraform -chdir=terraform/aws/environments/dev validate`.
3. Run `terraform -chdir=terraform/aws/environments/dev plan`. Review the
   planned resources, state addresses, and the
   [ACM validation CNAME](dns.md#certificate-validation). ACM validation
   still runs with application aliases disabled. Resolve any computed keys,
   record collisions, or unexpected replacements before applying the reviewed
   plan.
4. Confirm the cluster and add-ons are active, the certificate is issued, and
   RDS is available. Record the RDS address and validated certificate ARN in
   your operational handoff. These are child module outputs and currently
   have no dev root outputs. Read the identifiers through authorized AWS
   inventory or add explicit root outputs in a separate reviewed change.

Set up kubeconfig and verify cluster access using the actual cluster name.
The current naming inputs produce `shelful-dev`.

```bash
aws eks update-kubeconfig --region eu-central-1 --name shelful-dev
kubectl config current-context
kubectl get nodes
kubectl -n kube-system get daemonsets,deployments,pods
```

Check node readiness, pod networking, CoreDNS resolution, and add-on health.
Verify the VPC CNI actually uses the `aws-node` Pod Identity role. Healthy pods
alone cannot establish the source of CNI permissions while the node CNI
policy remains attached.

## Install controllers and deploy workloads

1. Install Argo CD, including its CRDs, in `argocd`. Install the AWS Load
   Balancer Controller with a reviewed pinned chart/version and matching IAM
   policy. See the
   [Argo CD installation guide](https://argo-cd.readthedocs.io/en/stable/getting_started/)
   and the
   [AWS controller Helm guide](https://docs.aws.amazon.com/eks/latest/userguide/lbc-helm.html).
   For Shelful, use the Terraform-managed Pod Identity association with
   service account `kube-system/aws-load-balancer-controller`. Adapt the
   controller guide's identity setup to this association. Verify the Pod
   Identity Agent, controller permissions, Ingress class `alb`, and discovery
   of the public subnets.
2. Create the `shelf-dev` namespace before provisioning Secrets. From a
   controlled network path, prepare the application databases and scoped
   logins, test database connectivity, and supply the
   [required Secrets](../security.md#required-kubernetes-secrets). Use RDS master
   access for database administration only. Configure registry access if
   required and verify the database and signing-key inputs before syncing.
3. Update the RDS address in the dev API values and auth database URL Secret,
   and set `alb.ingress.kubernetes.io/certificate-arn` in dev values to the
   newly validated ACM ARN. Render the dev chart, review the changes, and
   merge through Git. Coordinate [migrations](../database-migrations.md)
   before an incompatible application rollout.
4. Apply the AppProject and then the Application after Argo CD is ready.
   Refresh and inspect the diff, then sync manually as described in
   [GitOps](../gitops.md#inspect-and-sync).

   ```bash
   kubectl apply -f argocd/projects/shelf.yaml
   kubectl apply -f argocd/applications/shelf-dev.yaml
   ```

5. Check the Ingress address, events, the ALB HTTPS listener and certificate,
   and health in all target groups. Resolve health check or network issues
   before publishing DNS. For example, verify whether the configured ALB
   health path returns the expected response for each backend. Check Job
   completion and application readiness:

   ```bash
   kubectl -n shelf-dev get ingress shelf-app
   kubectl -n shelf-dev describe ingress shelf-app
   make migrations NAMESPACE=shelf-dev
   make rollout-status NAMESPACE=shelf-dev
   ```

## Publish application DNS

Set `enable_dns=true` persistently in dev tfvars and review the new plan.
Confirm the [tag lookup](dns.md#application-aliases) resolves to the ALB
created for this Ingress, then apply the reviewed plan. Verify public DNS,
TLS, target health, and frontend, auth, and API behavior through the published
hostnames. Exercise login and an API flow that reads or writes the database,
and record the results along with the deployed commit tags.
