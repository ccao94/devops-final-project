# Evidence

- drift.md, drift-detected.txt, drift-fixed.txt: Terraform detects and reverts a manual change
- rebuild.txt, rebuild-status.txt: full rebuild from scratch with make down then make up, then make deploy
- preview-up.txt, preview-namespace.txt, preview-down.txt: preview namespace created and destroyed for PR 99
- prometheus-targets.png: all scrape targets up
- grafana-dashboard.png, loki-logs.png: metrics and logs of the dev namespace
- ci-terraform-runs.png, ci-terraform-red.png, ci-terraform-green.png: the Terraform pipeline fails on a bad format (validate red, plan skipped), then passes with the plan artifact
- main-protection.png: merging into main requires an approving review
- docker-build.txt, docker-image.txt: the image builds from app/ and runs as the non-root user app (uid 10001)