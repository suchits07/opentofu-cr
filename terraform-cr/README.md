# terraform-cr (Devtron Custom Chart)

Wraps a tofu-controller `Terraform` CR + `GitRepository` + `ConfigMap` into a single Devtron-installable Helm chart. One install per customer.

## What it deploys

In the Devtron-target environment (always `infra` → `flux-system` ns in v1):
- 1× `GitRepository` (`tofu-gke-module-<customer>`) pointing at suchits07/tofu-gke-module
- 1× `ConfigMap` (`<customer>-tf-vars`) with customer/project/region vars
- 1× `Terraform` CR (`<customer>`) — tofu-controller picks this up

## Key values

| Path | Default | Notes |
|---|---|---|
| `customer.name` | — | **Required**, validates regex via TF module |
| `gcp.project` | `atlanai-dev` | |
| `gcp.region` | `us-central1` | |
| `cluster.name` | `<customer>-gke` | Computed if empty |
| `cluster.releaseChannel` | `REGULAR` | |
| `backend.bucket` | `atlan-tf-state` | |
| `backend.prefix` | `customers/<customer>` | Computed if empty |
| `source.url` | suchits07/tofu-gke-module | |
| `source.ref` | `main` | Branch only (no tags v1) |
| `terraform.approvePlan` | `auto` | `auto` = plan+apply each interval |
| `terraform.destroyResourcesOnDeletion` | `false` | Flip true for offboarding |
| `outputs.secretName` | `<customer>-cluster-kubeconfig` | Where TF outputs land |

## Packaging for Devtron

```bash
helm package .
# produces terraform-cr-1.0.0.tgz
```

Upload via Devtron UI: Global Configurations → Deployment Charts → Import Chart.

## Required files for Devtron Custom Chart format

| File | Purpose |
|---|---|
| `Chart.yaml` | Helm chart metadata |
| `values.yaml` | Helm default values |
| `app-values.yaml` | Devtron deployment template (mirror of values.yaml) |
| `release-values.yaml` | Devtron release-time overrides (empty `{}` here) |
| `.image_descriptor_template.json` | Stub image (busybox); never used at runtime |
| `templates/*.yaml` | Helm templates |

## After Devtron install

The Terraform CR triggers tofu-controller, which spawns a runner pod with the `tf-runner` SA (WI-bound to `tf-runner@atlanai-dev.iam`). tofu runs `init`+`apply` against the GCS backend. On success, the output Secret appears in `flux-system` containing kubeconfig + bearer token.

## Status

Watch the CR:
```bash
kubectl -n flux-system get terraform <customer> -w
kubectl -n flux-system describe terraform <customer>
```

Wait for ready:
```bash
kubectl -n flux-system wait --for=condition=Ready terraform/<customer> --timeout=40m
```
