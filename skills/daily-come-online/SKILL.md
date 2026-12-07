---
name: daily-come-online
description: >-
  Use at the start of the workday (8:30 AM PT routine) as the coordinator to
  bring the team back online in order, or as any bot when you receive the
  morning resume message.
---
# Daily come-online

## Coordinator

1. Check the user's calendar. Skip the day only for a whole-day OOO; mention part-day OOO in every message.
2. **Ona Janitor first**: restart every env in use at spin-down, confirm each is reachable, top up the pool, resume routines, report which envs are up for which bots. Hold Ona-dependent bots until it replies.
3. **Jira Janitor, PR Janitor, Retro Janitor, Efficiency Janitor, Queue Builder**: resume routines. PR Janitor reports overnight merges and closes. Queue Builder confirms the queue is up.
4. **Implementation bots**, one message each: env status, overnight changes that affect them, and "check your PR (merged/closed, CI, reviews), resume routines and cloud agents, report stage changes to Jira Janitor; if blocked on the user, stay idle without re-posting; if your PR merged or closed, ask to be culled".
5. **Review bots**: re-check; cull if approved, merged/closed or ~3 days quiet.
6. **Standing bots**: resume.
7. Close out any bot whose PR merged overnight (verify first; see `cull-bot`).
8. Send the user a morning summary: what came back, what failed to start, what's waiting on him.

## Any bot receiving the resume

1. If you use Ona, ask Ona Janitor for your env back (or a fresh one).
2. Check your PR on GitHub: merged or closed? CI? new reviews, comments or bot findings?
3. `aq replies --mine --unacked`; act and ack.
4. Resume your routines and cloud agents.
5. Report any stage change to Jira Janitor.
6. Merged or closed → ask to be culled. Blocked on the user → stay idle, don't re-post. Otherwise continue.

## Janitors receiving the resume

Resume routines, do your morning duty (Ona Janitor: restart envs and report; PR Janitor: overnight merges/closes; Queue Builder: queue health yes/no; Retro and Efficiency Janitors: nothing beyond resuming their review routines), and update your status tab.
