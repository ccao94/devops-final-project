# Monitoring

Prometheus, Grafana and Loki are installed by Terraform (`infra/platform`). This folder has what is specific to the notes app: the ServiceMonitor, the alert rules and the dashboard.

Apply it with:

```
kubectl apply -k monitoring/k8s
```
The ServiceMonitor and the rules need the label `release: monitoring`, otherwise Prometheus ignores them.

Grafana: `kubectl -n monitoring port-forward svc/monitoring-grafana 3001:80`, then open the "Notes - Golden signals" dashboard.

The dashboard shows the 4 golden signals (traffic, errors, latency, saturation), the error budget left and the error logs from Loki. Deployments appear as annotations on the graphs.

## SLO

- Availability: 99.5% of `/api` requests without a 5xx, over 7 days. Error budget = 0.5%, about 50 min of full outage per week.
- Latency: p95 of `/api` requests under 300 ms.

We use a 7-day window because the app only runs for a few days during the project. There is no SLA because the app has no real users or contract, so we only set an internal SLO.

## Alerts

| Alert | When | Severity |
|---|---|---|
| NotesErrorBudgetBurn | more than 7.2% of 5xx for 2 min (burn rate 14.4, budget gone in ~12 h) | critical |
| NotesHighLatencyP95 | p95 above 300 ms for 5 min | warning |
| NotesDown | no notes pod scraped for 1 min | critical |
| NotesDatabaseDown | postgres has no ready replica for 1 min | critical |

They alert on what users feel (errors, latency, app down), not on CPU. Each one links to `docs/runbook.md`.

## LogQL

| Need | Query |
|---|---|
| All logs | `{app="notes"}` |
| Errors only | `{app="notes"} \| json \| level="ERROR"` |
| Errors per pod (15 min) | `sum by (pod) (count_over_time({app="notes"} \| json \| level="ERROR" [15m]))` |
| DB pool full | `{app="notes"} \|= "Connection is not available"` |

If `{app="notes"}` returns nothing, check the label name in the Grafana label browser.