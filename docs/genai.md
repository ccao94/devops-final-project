# GenAI declaration

We used Claude. It helped us write configuration files (Terraform, Kubernetes manifests, workflows, Dockerfile, alert rules, dashboard) and understand the errors we got in the CI or on the cluster. We also used it to draft the README files, the PR descriptions, some review comments, the runbook and the postmortem.

We did not merge anything without checking it. Every change went through a pull request reviewed by another member, with a green CI. We also tested on a real cluster: we rebuilt the platform from zero with `make down` and `make up`, checked the alerts in Prometheus and the dashboard in Grafana, and built the image on Windows and on Mac.

The AI made mistakes, and we had to fix them. It chose an alpine image with no arm64 version, so the app did not run on Mac. It wrote a dashboard query that divided by 0 when there was no traffic. It once commented on a line that was not in our file. A VS Code extension also changed the Java version by itself, and we reverted it.

The incident was played for real on our cluster. The timeline and the postmortem use the times and logs we measured in `docs/evidence/incident/`. We never gave a password, a token or a kubeconfig to the AI.

## Contributions

**Cao (R3, R6).** I fixed the Dockerfile after the code moved to `app/`: multi-stage build, pinned images, non-root user and arm64 support. I configured the metrics and JSON logs of the app, then wrote the ServiceMonitor, the alert rules, the Golden signals dashboard and the monitoring README. As the owner of the repository, i also set up the protection of `main` and the GHCR package access.

**Igor (R1, R2).** I moved the code to `app/` and built the CI pipeline step by step: lint (Checkstyle, gitleaks, hadolint, kustomize), tests with SpotBugs and JaCoCo, then the Trivy scans. The image is pushed to GHCR with the commit SHA as tag, for amd64 and arm64. When Trivy found a real CVE in the PostgreSQL driver, i upgraded it.

**Laurent (R5, R8).** I wrote the Terraform code: the kind cluster, the monitoring stack, one namespace and one state per environment, and a preview environment for each PR. I added the Terraform workflow with Checkov, the Makefile and most of the README. I tested the rebuild from 0, showed a drift, and ran the incident to collect the evidence.

**Léon (R4, R7).** I wrote the Kubernetes manifests with Kustomize: 1 base and 4 overlays, with probes, resource limits and the PostgreSQL StatefulSet. I wrote the preview workflow and the hybrid and multi-cloud section of the README. For the incident, I wrote the runbook, the postmortem and the fix that adds the NotesDatabaseDown alert.