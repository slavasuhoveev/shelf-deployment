# Local development

Install Docker, kubectl, Helm, Minikube, and Make. Run these commands from the
deployment repository root. The Makefile uses the Docker driver, the
`minikube` profile, and the `shelf-local` namespace by default. Check
`make context` before running local Kubernetes or Helm mutations because they
use the active kubeconfig context.

## First run

Build or obtain the three service images in Docker before loading them into
Minikube. Use the service repositories' own build instructions. Tag the images
`ghcr.io/slavasuhoveev/shelf-auth:develop`,
`ghcr.io/slavasuhoveev/shelf-api:develop`, and
`ghcr.io/slavasuhoveev/shelf-front:develop`.

Create a development RSA signing key in a private, untracked location using
the auth service's setup instructions. Start Minikube, confirm the context,
and create the namespace before creating the signing-key Secret.

```bash
make minikube-start
make context
make namespace
kubectl create secret generic shelf-auth-keys \
  --from-file=k1-2025-08-30.pem=../shelf-auth/devkeys/k1-2025-08-30.pem \
  -n shelf-local
make local
```

Adjust the source path for your checkout. If you use another key ID, match the
filename inside the Secret to the configured `shelfAuth.env.SIGNING_KEY_KID`
with the `.pem` extension. The chart mounts the Secret at
`/run/secrets/keys`.

| Service | Local address |
| --- | --- |
| Frontend | `http://localhost:3000` |
| Auth | `http://localhost:8081` |
| API | `http://localhost:8082` |

`make local` deploys the release and keeps the port forwards in the foreground.
Use Ctrl+C to stop forwarding. Run `make local-up` to deploy without
forwarding or `make port-forward` to start forwarding an existing deployment.

## Rebuild and update

After rebuilding a service with its `develop` tag, run `make local-update`.
It loads all three images,
upgrades the release, restarts the application Deployments, and waits for
their rollout status. For an update that changes a
migration Job template, follow the [migration procedure](database-migrations.md#local-reruns).
Check workloads with `make status` and stream service logs with the targets
in the [command reference](commands.md).

Minikube loads the tags set by `AUTH_IMAGE`, `API_IMAGE`, and `FRONT_IMAGE`.
Run `make images-list` to see which of those image references are available
in the selected profile. When overriding the tags, keep the chart image
references aligned. Use
[local values](../environments/local/values.yaml) for image settings,
database settings, and browser-facing origins. Port overrides
(`FRONT_PORT`, `AUTH_PORT`, `API_PORT`) adjust forwarding only. Align any
affected service URLs and CORS settings. If you change the namespace, update
both `NAMESPACE` and `global.namespace`, and create the Secret there.

Stop the local environment with `make local-down`. It stops the Minikube
profile selected by `MINIKUBE_PROFILE`, independently of the active
kubeconfig context.
