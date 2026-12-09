---
name: daily-spin-down
description: >-
  Use when the user calls EOD, or at 6 PM PT at the latest, as the coordinator
  to spin every bot down, or as any bot receiving the spin-down message.
---
# Daily spin-down

At EOD (the user's call, or 6 PM PT at the latest) no new work starts. Work already in progress finishes, then that bot spins down. Idle or blocked bots spin down right away.

## Coordinator

1. If the 6 PM routine fires and everyone is already down, stop.
2. Send every working bot the spin-down message (below). Leave alone any bot the user explicitly said keeps working.
3. Ona Janitor: stop growing the pool, stop released envs, keep envs available for bots still finishing, then **stop (don't delete)** envs still in use and pause routines once the last bot is done.
4. Other janitors (Jira, PR, Queue, Efficiency): pause routines. Queue Janitor keeps the queue server and watchdog serving. Efficiency Janitor first runs the day's meta review (efficiency + retro) if it hasn't run yet, even on an early EOD.
5. Collect replies; give the user a short list of what's waiting on him tomorrow (full PR URLs).

```
Start no new work. If you have work in progress, finish it, then spin down. If you're idle or blocked, spin down now. Spinning down: push anything mid-flight, stop your cloud agents, pause your own watch/babysit routines. Tell Ona Janitor whether your env is still in use or can be released. PRs already in the merge queue can stay there. Don't resume until the morning resume message.
```

## Any bot receiving it

0. Work in progress? Finish it first (no new work), then continue below. Idle or blocked? Continue now.
1. Push anything mid-flight; leave the branch in a state you can explain in one line.
2. Stop your cloud agents. Pause your routines.
3. Tell Ona Janitor: "still in use, stop it" or "release it".
4. Make sure each of your open queue items is still true.
5. Reply in one line: where you stopped and what you'll pick up.
6. Don't do anything else until the morning resume.
