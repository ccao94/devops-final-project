# DevOps Final Project

Team: Cao, Igor, Laurent, Léon.

## Purpose

## Infrastructure

The platform runs locally on a kind cluster managed by Terraform: the cluster, the monitoring stack (Prometheus, Grafana, Loki), the `dev`, `staging` and `prod` namespaces and one namespace per pull request. Everything goes through the Makefile. Layout, state, secrets, drift and CI are described in [infra/README.md](infra/README.md).

### Prerequisites

| Tool | Version / note |
|---|---|
| Docker Desktop | running, at least 4 GB of RAM allocated |
| Terraform | 1.6 or later (tested with 1.17.3) |
| kubectl | any recent version |
| kind | v0.33.0 or later, required by the `kindest/node:v1.37.0` image |
| make | included on macOS and Linux, `winget install ezwinports.make` on Windows |

On Windows, run `make` from Git Bash or WSL, not from PowerShell or cmd.

### Quick start

```
make up
export KUBECONFIG=~/.kube/notes-config
make status
make deploy ENV=dev
```

The first `make up` takes about 10 minutes (monitoring images to download), then under 5 minutes. `make down` removes everything. Versions are pinned (providers, charts, node image by digest), so every member gets the same cluster on Mac and Windows.

### Monitoring access

```
kubectl -n monitoring port-forward svc/monitoring-grafana 3001:80
```

Grafana is then on http://localhost:3001. The admin password is read from the cluster, never stored in the repository:

```
kubectl -n monitoring get secret monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo
```

### Rebuild test

The platform was destroyed and rebuilt from scratch on `main` with `make down` then `make up` ([docs/evidence/rebuild.txt](docs/evidence/rebuild.txt)).

### Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| `make` fails on Windows | Terraform not in PATH, or PowerShell does not understand shell syntax | install with winget, run from Git Bash or WSL |
| kubectl shows other pods or "connection refused" | `KUBECONFIG` not exported in this terminal | `export KUBECONFIG=~/.kube/notes-config` |
| `make down` fails after a reboot | the kind containers are stopped | `docker start notes-control-plane notes-worker` then `make down` |
| `kind load` fails with "containerd config version: 4" | kind CLI too old for the node image | upgrade kind to v0.33.0 or later |
| Helm "no cached repo found" | the Helm provider used the machine's Helm config | fixed: the provider uses its own config and cache in `infra/platform/.helm/` |
| Helm "cluster unreachable" on the first plan | the Helm provider needs a cluster that does not exist yet | `make up` creates the cluster first with `-target=module.cluster` |