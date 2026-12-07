# Terraform remote state

The dev [S3 backend declaration](../../terraform/aws/environments/dev/backend.tf)
is commented out. The adjacent [backend configuration](../../terraform/aws/environments/dev/backend.hcl)
contains a placeholder bucket name and uses `aws/dev/terraform.tfstate` in
`eu-central-1`. It sets `encrypt=true` and `use_lockfile=true`. S3-native
locking uses the `.tflock` companion object and requires no DynamoDB table.
See the [Terraform S3 backend reference](https://developer.hashicorp.com/terraform/language/backend/s3).

## Bootstrap the bucket

During an authorized future deployment, select a globally unique bucket name,
confirm AWS account and [costs](costs.md), and initialize and plan the
[bootstrap root](../../terraform/aws/bootstrap/). Provide the selected
`bucket_name` input through an approved variable file or the CLI. Apply the
reviewed bootstrap plan and use its bucket-name output in the dev backend
settings.

The bucket uses versioning, SSE-S3 (AES256), all four S3 public-access blocks,
`prevent_destroy=true`, and `force_destroy=false`. Bootstrap state stays
local and requires a secure recoverable backup. Keep the bootstrap root and
bucket independent of dev deployment and teardown.

## Initialize or migrate dev state

1. Confirm the correct account, bucket, state key, and operator permissions.
   Check for an existing remote state and determine whether existing local
   state is authoritative. Coordinate exclusive access during the transition
   and back up authoritative local state securely before changing backends.
2. Set the actual bucket name in `backend.hcl` and enable the backend block.
   Run one of the following from the repository root.

   For a fresh setup or to connect to an existing authoritative remote state:

   ```bash
   terraform -chdir=terraform/aws/environments/dev init -backend-config=backend.hcl
   ```

   To move authoritative existing local state into the confirmed S3 key:

   ```bash
   terraform -chdir=terraform/aws/environments/dev init -backend-config=backend.hcl -migrate-state
   ```

3. Verify the expected resource addresses using `terraform state list`
   from the dev root. Check that the remote state is versioned and locking
   works. Review the next plan for unexpected adds, replacements, or
   deletions before applying anything.

## Permissions and files

Give the dev operator `s3:ListBucket` scoped to the state prefix,
`s3:GetObject` and `s3:PutObject` on the state key, and
`s3:GetObject`, `s3:PutObject`, and `s3:DeleteObject` on the lock key.
Separate bootstrap permissions from ordinary dev state access. Use
[AWS temporary credentials](security.md#human-and-automation-access) for the
backend and provider. Keep credentials out of backend arguments and configuration.

Track `.terraform.lock.hcl` for provider versions and checksums. The S3
`.tflock` object coordinates concurrent Terraform operations. Keep state,
state backups, plans, `.terraform/`, crash logs, and sensitive variable files
out of Git. The [ignore rules](../../.gitignore) cover common patterns.
No AWS account or backend operations were performed during the documentation
refactor.
