# Routines and listeners

Every scheduled or event-driven thing the team runs. Times are Pacific. Routines run on their own schedules around the clock.

| Owner | Routine | Trigger | What it does |
|---|---|---|---|
| EA | Refresh Attention Queue Page (v1) | every 15 min | **Paused** (replaced by queue v2). Pending Trevor's decision to delete. |
| Ona Janitor | Morning cleanup | ~9 AM PT daily | Reclaim envs whose bots are finished and whose PRs pass CI; report only on action or problem. |
| Ona Janitor | Idle stop | Periodic (often enough to catch 3 idle hours) | Stop (not delete) any env with no activity for 3 hours; ensure a free spare exists. |
| Jira Janitor | PR watch | Trevor opens or merges a PR in <org>/<repo> | Match to a ticket; propose moves or new tickets; quiet if in order. |
| Jira Janitor | Epic health review | Every other Friday | Gather evidence, propose health / health-update field changes on Trevor's epics for his review. |
| PR Janitor | `pr-attention-sweep` | Hourly (~:23) | Ping owners about new merge conflicts, merge-queue removals and new `bin/pr-ready-check` failures; spot superseded PRs; report merges/closes; update status tab and "In flight" board. Once a day: check every owned open PR has its owner's GitHub listener and ask the owner to save one if missing. |
| PR owners | Per-PR GitHub listener | GitHub events on that PR (babysit event pack: ci-failed, ci-passed, reviews, comments, review threads, pr-pushed, pr-merged, pr-closed) | Wake the owner (WakeParent) for anything actionable; silent on noise. Saved when the bot opens or takes the PR; deletes itself on merge/close. Events wake the owner right away. |
| Queue Janitor | Queue sweep | Hourly | Check open queue items against PRs, Jira, culled bots and newer items; resolve or supersede clearly moot ones with a note and tell the owner; flag duplicates. |
| Queue Janitor | Answer relay | Webhook (queue `reply.created`) | Pass Trevor's queue answers to the posting bot with priority; ignore `agent_reply.created`. |
| Queue Janitor | Token check | ~10 AM PT daily | Check whether the read-only GitHub token for PR-state chips is org-approved. |
| Queue Janitor | Keep-alive watchdog | box process | Restart the queue server or its network if either drops. |
| dr eggbot | Transcript healthcheck | ~8:44 AM PT, weekdays | Scans bots' transcripts, the queue and PRs for recurring friction and proposes a rule, skill, template or check. Posts to the attention queue, at most 3 items per run; quiet when there's nothing to say. Replaces Efficiency Janitor's daily retro. [Role](../roles/dr-eggbot.md) |
| dr eggbot | Routine healthcheck | ~8:49 AM PT, Mondays | Audits routines and spend from the usage report by bot and routine, dead routines and janitor overlap. Same queue limits. Replaces Efficiency Janitor's efficiency scan. |
| Single-task bots | (none for their own PRs, except a merge-queue babysit) | — | Bots don't poll their PRs. Each owner keeps one GitHub listener on its own PR (row above). The only other exception is the bounded requeue watcher in [merge-queue-babysit](../skills/merge-queue-babysit/SKILL.md), only when Trevor asked for requeueing, deleted once the PR is queued. PR Janitor no longer sends owners CI or review notices. To follow someone else's PR, message PR Janitor `subscribe <PR URL>`. |

## Conventions for writing a routine

- Prompt says exactly what to check and when to stay silent ("if nothing changed, send nothing").
- Only message Trevor when something needs him; otherwise update status/activity in the queue.
- Use `aq activity log --key <stable-key>` so retries are harmless.
- Single-task bots delete their routines at close-out.
