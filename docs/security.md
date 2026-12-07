# Deployment security

Keep database passwords, JWT signing keys, API tokens, GitHub credentials,
AWS credentials, and Terraform state and plans out of Git. Kubernetes Secret
manifests with embedded base64 data still expose the underlying values.
Use environment-specific material and keep access to the namespace and its
Secrets scoped to operators and workloads that need it.

## Required Kubernetes Secrets

| Secret reference | Consumer |
| --- | --- |
| `shelf-auth-keys` | Auth Deployment, mounted under `/run/secrets/keys` |
| `shelf-auth-secrets` / `database-url` | Dev auth Deployment and migration Job via `DATABASE_URL` |
| `shelf-api-secrets` / `postgres-password` | Dev API Deployment and migration Job via `POSTGRES_PASSWORD` |

The chart expects these Secrets to be supplied independently. See
[local signing-key setup](local-development.md#first-run) and
[dev deployment](aws/deployment.md#install-controllers-and-deploy-workloads).
The chart's bundled PostgreSQL settings use disposable local defaults.
Keep real credentials out of values and use application-specific database
credentials in dev. Reset or revoke any real credentials exposed in a
repository or logs.

Service CI owns GHCR publication credentials. If dev packages require
authentication, arrange a namespace-scoped pull mechanism before deployment.
The current chart has no `imagePullSecrets` configuration. Keep human access,
automation identity, and runtime identity separate. See
[AWS identity and access](aws/security.md#human-and-automation-access).

Production secret delivery remains open. Evaluate AWS Secrets Manager with an
in-cluster integration such as External Secrets Operator, or encrypted GitOps
approaches such as SOPS or Sealed Secrets. Define creation, rotation, recovery,
and audit responsibilities before selecting a mechanism.
