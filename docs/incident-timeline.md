# Incident timeline

Date: 2026-12-15. All times in UTC. Measured times come from `docs/evidence/incident/` (`timeline.md`, `traffic.log`, `03-diagnosis.txt`).

| Time (UTC) | Phase | Event | Who |
|---|---|---|---|
| 18:19:30 | Baseline | Traffic at ~1 req/s, all `200`, no alert firing (`00-baseline.txt`) | Laurent |
| 18:24:50 | Fault | postgres StatefulSet scaled to 0 in `dev` by an automated injection, at a random time unknown to the operator (`01-injection.txt`) | script |
| 18:24:52 | Impact | First `500` on `/api/notes`; every request now hangs 30 s (Hikari timeout) | - |
| 18:30:36 | Detect | `NotesErrorBudgetBurn` firing (critical), incident opened (`02-alert-firing.json`) | Laurent |
| 18:31:36 | Diagnose | Loki query `{app="notes", namespace="dev"} \| json \| level="ERROR"`: `UnknownHostException: postgres` and Hikari timeouts (`04-loki-errors.json`) | Laurent |
| 18:31:36 | Diagnose | `kubectl get statefulset postgres`: `0/0`; events show `Killing pod/postgres-0` at 18:24:50; no recent rollout, so no rollback needed (`03-diagnosis.txt`) | Laurent |
| 18:37:06 | Mitigate | Decision: scale postgres back to 1 (`05-mitigation.txt`) | Laurent |
| 18:37:08 | Mitigate | postgres-0 ready | Laurent |
| 18:37:15 | Verify | `/api/notes` answers `200` again | Laurent |
| 18:40:07 | All-clear | Alerts resolved, all-clear (`06-verify.txt`) | Laurent |
| 19:31:54 | Fix | PR #33 adds the `NotesDatabaseDown` alert, reviewed and merged | Léon |
| 19:35:50 | Verify fix | Same fault injected again in `dev` | Laurent |
| 19:37:33 | Verify fix | `NotesDatabaseDown` firing, 1 min 43 s after the injection (`07-fix-verified.md`) | Laurent |
| 19:48:05 | Verify fix | Postgres back, `NotesDatabaseDown` resolved | Laurent |

## Durations

| Metric | Value |
|---|---|
| Time to detect (fault to alert) | 5 min 46 s |
| Time to mitigate (fault to postgres ready) | 12 min 18 s |
| Time to resolve (fault to alert resolved) | 15 min 17 s |
| Service fully unavailable | 18:24:50 to 18:37:08, about 12 min |
| Time to detect the same fault with the new alert | 1 min 43 s (was 5 min 46 s) |
