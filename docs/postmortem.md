# Postmortem: API errors after the database stopped (dev)

**Date:** 2026-12-15 · **Severity:** SEV2 · **Duration:** 15 min 17 s (18:24:50 to 18:40:07 UTC) · **Authors:** Léon · **Status:** complete · **Blameless:** this document looks for causes in the system, not in people.

## Summary

This was a planned fault-injection exercise, run like the incident simulation of Lab 5: the fault was injected automatically with one kubectl command, at a random time unknown to the operator, who only knew an incident would happen. Detection, diagnosis and the mitigation decision were done by the on-call operator, and the fix by the team. At 18:24:50 UTC the PostgreSQL StatefulSet of `dev` was scaled to 0. The API answered `500` on `/api/notes` for about 12 minutes, until the database was brought back at 18:37:08. The incident was detected by the `NotesErrorBudgetBurn` alert and mitigated by scaling the database back to 1 replica.

## Impact

- The service was fully unavailable from 18:24:50 to 18:37:08 UTC (about 12 min): every request failed.
- 23 failed requests out of 600 in the simulated traffic (`docs/evidence/incident/traffic.log`). The number is low because each request hung 30 s before failing, so the client sent far fewer requests during the outage. Real users would have seen 30 s waits followed by errors.
- Error budget: the 7-day budget was fully consumed. The *Error budget left* panel showed a negative value because the cluster was new and the 7-day window contained almost only the incident.
- Only `dev` was affected. No data was lost (the volume was kept).

## Timeline

See [incident-timeline.md](incident-timeline.md). Time to detect 5 min 46 s, time to mitigate 12 min 18 s, time to resolve 15 min 17 s.

## Root cause (5 Whys)

1. **Why did the API return 5xx?** The application could not reach its database (`UnknownHostException: postgres`).
2. **Why?** The postgres StatefulSet had 0 replicas, so the `postgres` service had no pod behind it.
3. **Why?** It was scaled to 0 by a command run directly on the cluster, outside Git, and nothing prevents that.
4. **Why did it take almost 6 minutes to detect?** Our only alerts watch the user symptom (error rate over a 5-minute window, plus `for: 2m`). Nothing watched the database directly.
5. **Why?** Monitoring was designed around the API SLO; the dependencies of the API were not covered.

**Root cause:** the database is a single point of failure that was not monitored, and manual changes on the cluster are possible without review.

## Contributing factors

- One postgres replica, no standby.
- Anyone with kubectl access can scale any workload.
- No alert on the dependencies of the API.
- The `notes` pods stayed `Ready` the whole time: the readiness probe does not check the database, so Kubernetes kept sending traffic to pods that could only fail.
- The Hikari connection timeout is 30 s: each request held a thread for 30 s before failing. p95 latency reached 30 s and `NotesHighLatencyP95` went pending.

## What went well

- The burn-rate alert fired before any user report.
- The Loki query pointed at the database within one minute of the alert.
- Mitigation was one command, and the app reconnected by itself 7 s later. No restart was needed.

## What went wrong

- Nothing pointed at the database: the only alert was on the API error rate, so it took almost 6 minutes to fire and the cause had to be found in the logs.
- Kubernetes kept the `notes` pods `Ready` and kept sending them traffic while they could only fail.
- Each request hung for 30 s before failing, so users would have waited for nothing instead of getting a fast error.
- Only one person was on call during the exercise and held every role at once: deciding, debugging and writing the timeline. Nobody was free to step back and coordinate.

## Lessons learned

- Alert on symptoms first, but also on critical dependencies, to shorten detection and diagnosis.
- Changes to the cluster should go through Git, like the rest.
- A long connection timeout turns an outage into slow failures; failing fast would be clearer for users and for monitoring.
- Only one person was on call during the exercise; the roles of the course (Incident Commander, Technical Lead, Communications Lead, Scribe) should be split next time, so that someone decides while someone else debugs.

## Actions

| Action | Type | Owner | Deadline | Priority | Status |
|---|---|---|---|---|---|
| Add the `NotesDatabaseDown` alert and its runbook section | Detection | Léon | 2026-12-17 | P1 | done (PR #33; the same fault is now detected in 1 min 43 s instead of 5 min 46 s, see `07-fix-verified.md`) |
| Document that changes to the cluster go through a PR, not kubectl | Prevention | Laurent | 2026-12-18 | P2 | todo |
| Lower the Hikari connection timeout (e.g. 3 s) so requests fail fast | Response | Igor | 2026-12-18 | P2 | todo |
| Evaluate a managed or replicated PostgreSQL for staging and prod | Prevention | Cao | 2026-12-20 | P3 | todo |
| Assign the four incident roles (IC, Tech Lead, Comms, Scribe) before the next exercise and add them to the runbook | Response | Léon | 2026-12-20 | P3 | todo |
