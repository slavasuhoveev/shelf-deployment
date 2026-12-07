# Helm chart and values

The [shelf-app chart](../charts/shelf-app/) describes the three services,
Deployments, database StatefulSets and Services, migration Jobs, and Ingress.
Put shared resource structure in [templates](../charts/shelf-app/templates/).
Put common configuration in [chart defaults](../charts/shelf-app/values.yaml).
Choose image tags, namespaces, hostnames, CORS origins, replicas, resource
requests and limits, and feature switches in the [local](../environments/local/values.yaml)
or [dev](../environments/dev/values.yaml) overlay.

Local values use `develop` images, in-cluster databases, and port forwards.
Dev values use commit SHA tags, external PostgreSQL, and an ALB Ingress. Dev
sets requests and limits for all three services. Keep cloud credentials in
[Secrets](security.md), with only references in values.

## Lint and render

From the deployment repository root, run the following. The Makefile selects
the values file from `ENV`.

```bash
make lint ENV=local
make template ENV=local
make lint ENV=dev
make template ENV=dev
```

Review image tags, `global.namespace`, database toggles and Secret references,
Ingress rules, and Job changes in the rendered output. The namespace in
`global.namespace` controls manifest metadata, so keep it aligned with the
release namespace or Argo CD destination. Lint and render are local checks.
Runtime health depends on image availability, referenced Secrets, the database,
and an operational Ingress controller.

The local `shelfAuth.env` overrides provide `DATABASE_URL` to both the auth
Deployment and its [migration Job](database-migrations.md).
