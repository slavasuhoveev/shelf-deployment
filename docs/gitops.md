# GitOps delivery

Each application repository owns its test, lint, container build, and GHCR
publication pipeline. Cloud images use the Git commit SHA as the tag so the
running image can be traced to service source. Keep the dev overrides pinned to
published SHA tags. The chart's fallback tags are unsuitable for cloud
releases.

## Deploy an application change

1. Merge the service change and confirm CI published the corresponding SHA tag.
2. Update the service's `image.tag` in [dev values](../environments/dev/values.yaml).
   Render the dev manifests and review application and
   [migration Job](database-migrations.md) changes together.
3. Merge the deployment change to `main`. Refresh and review the Argo CD diff.
4. Explicitly sync the Application after review and any required migration
   preparation. Verify the new images, rollout, and service health.

The [Application](../argocd/applications/shelf-dev.yaml) is named `shelf-dev`
in `argocd`. It tracks `main`, renders `charts/shelf-app` with
`../../environments/dev/values.yaml`, and deploys into `shelf-dev` on the
same cluster. It enables `CreateNamespace=true` and has no automated sync
policy. The [AppProject](../argocd/projects/shelf.yaml) restricts the source
repository and destination and allows Namespace as a cluster-scoped resource.

## Inspect and sync

Use an Argo CD CLI session connected to the intended cluster's Argo CD server.

```bash
make argo-refresh
make argo-diff
make argo-status
```

`OutOfSync` means live resources differ from desired state. `Synced` reports
agreement with Git. `Healthy` reports Argo CD's assessment of resource health.
Verify endpoints separately, especially on the first deployment.

For an authorized cloud rollout, run `argocd app sync shelf-dev` after review.
Use Git to publish image updates, including reverting to an earlier image if
necessary. Check schema compatibility before reverting an image. Reconcile
emergency changes such as a manual image override back into Git.

For initial Argo CD setup and dependency ordering, see the
[AWS deployment runbook](aws/deployment.md).
