# AWS security

## Human and automation access

Use IAM Identity Center for human AWS access with temporary credentials and
separate roles for infrastructure operations and routine inspection. EKS uses
API authentication and currently grants bootstrap cluster-admin permissions
to the cluster creator. Review explicit EKS access entries and least-privilege
Kubernetes RBAC before expanding access. Keep long-lived AWS keys out of service
repositories, workloads, and backend configuration. Future GitHub Actions
Terraform access should use OIDC with scoped role trust and permissions.
Identity Center and CI federation are operational requirements or plans;
the dev root does not provision either.

## EKS workload identities

| Identity | Configuration |
| --- | --- |
| EKS control plane | EKS service role with `AmazonEKSClusterPolicy` |
| Managed worker group | EC2 role with `AmazonEKSWorkerNodePolicy`, `AmazonEC2ContainerRegistryPullOnly`, and the retained `AmazonEKS_CNI_Policy` |
| VPC CNI | Separate Pod Identity association for `kube-system/aws-node` with its own `AmazonEKS_CNI_Policy` |
| AWS Load Balancer Controller | Separate Pod Identity association for `kube-system/aws-load-balancer-controller` and the [repository IAM policy](../../terraform/aws/modules/iam/policies/aws-load-balancer-controller.json) |

Worker policy grants ECR pull access without a separate public ECR policy.
Both Pod Identity roles trust `pods.eks.amazonaws.com` for
`sts:AssumeRole` and `sts:TagSession`, and match requested session tags for
the configured cluster name, namespace, and service account.
See [EKS Pod Identity session tags](https://docs.aws.amazon.com/eks/latest/userguide/pod-id-abac.html).

Keep CNI access on the worker role until real bootstrap and CNI credential
verification succeed. Check the runtime identity of both controllers and
review the controller policy against the installed version before retiring
fallback permissions. Verify metadata options on running nodes. A launch
template and explicit IMDSv2 enforcement are deferred.

## Network and credential boundaries

The EKS public API is enabled and restricted to the input CIDR list, currently
one `/32`, and the private endpoint is enabled. Review the allowlist for the
current operator network each time. Public workers have public IPv4 addresses
in the [network design](architecture.md#network-and-compute). Check their
effective reachability and security groups in a future deployment.

RDS uses private subnets, encrypted storage and no public access. Its
Terraform security group permits inbound TCP 5432 from the EKS cluster
security group and declares no egress rules. Confirm that the actual pod
network path uses the allowed source group. RDS stores the master password in
AWS Secrets Manager. Use it only for database administration. Supply
application-specific credentials via [Kubernetes Secret references](../security.md);
the current chart shares the respective service's database credentials
with its migration Job. Separate migration and runtime roles, secret
delivery and rotation, and production hardening remain
[future work](../roadmap.md).
