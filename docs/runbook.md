# Runbook

Each alert links to one section below. Start with the dashboard **Notes - Golden signals** (`kubectl -n monitoring port-forward svc/monitoring-grafana 3001:80`), then follow the steps. Mitigate first, fix through a pull request afterwards.

## high-error-rate

**Alert:** `NotesErrorBudgetBurn`, more than 7.2% of `/api` answers are 5xx for 2 minutes.

1. Which namespace? Dashboard, panel *Errors*, filter on the namespace.
2. Logs of the errors in Grafana Explore (Loki): `{app="notes"} | json | level="ERROR"`
3. Pods and database:
   ```
   kubectl -n <ns> get pods
   kubectl -n <ns> get statefulset postgres
   ```
4. Recent deployment? `kubectl -n <ns> rollout history deployment/notes`

**Mitigate:** database down, see [database-down](#database-down). Bad deployment: `kubectl -n <ns> rollout undo deployment/notes`.

## high-latency

**Alert:** `NotesHighLatencyP95`, p95 of `/api` above 300 ms for 5 minutes.

1. Dashboard, panels *Latency* and *Saturation*: memory near the 512Mi limit, JDBC connections waiting above 0?
2. Pool exhaustion in the logs: `{app="notes"} |= "Connection is not available"`
3. `kubectl -n <ns> top pods` (if metrics-server is installed) and `kubectl -n <ns> get pods` (restarts).

**Mitigate:** `kubectl -n <ns> scale deployment/notes --replicas=3`, then look for the slow query or the recent change.

## pods-not-running

**Alert:** `NotesDown`, no notes pod scraped for 1 minute.

1. `kubectl -n <ns> get pods` : CrashLoopBackOff, ImagePullBackOff, Pending?
2. `kubectl -n <ns> describe pod <pod>` (Events at the bottom) and `kubectl -n <ns> logs <pod> --previous`
3. ImagePullBackOff: does the tag exist in GHCR and is the package public?

**Mitigate:** `kubectl -n <ns> rollout undo deployment/notes` to go back to the last working image.

## database-down

**Alert:** `NotesDatabaseDown`, the postgres StatefulSet has no ready replica for 1 minute. Usually fires together with `NotesErrorBudgetBurn`.

1. `kubectl -n <ns> get statefulset postgres` : READY `0/0` (scaled to 0) or `0/1` (pod not ready)?
2. Scaled to 0 or crashing? `kubectl -n <ns> describe statefulset postgres` and `kubectl -n <ns> get events --sort-by=.lastTimestamp | tail`
3. Volume problem: `kubectl -n <ns> get pvc`

**Mitigate:** `kubectl -n <ns> scale statefulset/postgres --replicas=1` then `kubectl -n <ns> rollout status statefulset/postgres`. The app reconnects by itself, check that `/api/notes` answers 200 and that the alert resolves.
