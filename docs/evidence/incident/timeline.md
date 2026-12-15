| Time (UTC) | Event |
|---|---|
| 18:24:50 | Fault injected: postgres StatefulSet scaled to 0 in dev |
| 18:30:36 | Alert firing: NotesErrorBudgetBurn  |
| 18:37:06 | Mitigation started: postgres scaled back to 1 |
| 18:37:08 | Postgres ready |
| 18:37:15 | /api/notes answers 200 again |
| 18:40:07 | Alert resolved, all-clear |

- Time to detect: 5 min 46 s
- Time to mitigate (injection to postgres ready): 12 min 18 s
- Time to resolve (injection to alert resolved): 15 min 17 s
- Failed requests during the incident: 23 (see traffic.log)
