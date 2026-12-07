# Database migrations

The chart renders two regular Kubernetes Jobs when their per-service
`migration.enabled` values are true. Both are enabled in local and dev.

| Job | Command and input |
| --- | --- |
| [shelf-auth-migrate](../charts/shelf-app/templates/shelf-auth-migration-job.yaml) | Runs `migrate` against `/migrations` using `DATABASE_URL` |
| [shelf-api-migrate](../charts/shelf-app/templates/shelf-api-migration-job.yaml) | Runs `alembic upgrade head` with the API PostgreSQL environment |

Each Job uses the corresponding application image tag and values for
`env` and `secretEnv`. The current chart can create Jobs and Deployments in
the same sync. Review database readiness, credentials, and the order of
schema and application changes before syncing dev. Plan an explicit migration
window for incompatible changes.

## Inspect Jobs

```bash
make migrations
make migration-logs
kubectl describe job shelf-auth-migrate -n shelf-local
kubectl describe job shelf-api-migrate -n shelf-local
```

For authorized dev inspection, switch to the dev context and use
`NAMESPACE=shelf-dev` with the Make targets. Check completion and failure
events as well as logs. The log target tolerates missing or failed log reads.

## Local reruns

Kubernetes Job pod templates are immutable. An image tag, command, or env
change in an existing fixed-name Job can cause an upgrade or sync to fail.
A completed Job also needs recreation to run again. After verifying the local
context and loading the intended images, run `make -j1 migrations-rerun`
against an existing release. This deletes and recreates both Jobs through a
Helm upgrade. Review their results before relying on the new schema. For a
dev sync, review and coordinate recreation of the affected Jobs and keep
application changes in Git. See [GitOps](gitops.md).

A future Argo CD migration lifecycle should define when to run Jobs relative
to rollouts, failure behavior, cleanup, and schema compatibility. If using
PreSync hooks, ensure the namespace, Secrets, and database exist before the
hook runs. Separate migration and application DB roles are also planned.
