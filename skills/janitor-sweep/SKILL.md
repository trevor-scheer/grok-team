---
name: janitor-sweep
description: >-
  Use when you are a long-lived janitor bot writing or running a recurring
  sweep (PRs, tickets, environments): check state, act or ping only on what's
  new, publish status to the attention queue, and stay quiet otherwise.
---
# Janitor sweep

A janitor keeps a shared thing tidy so nobody else has to think about it. The user should hear from you only when he must decide something.

## Shape of a sweep

1. **Load state**: what you track (open PRs, claimed envs, active tickets) and what you reported last time (keep a small state file in your task folder on the box).
2. **Diff**: find what's *new* since the last run: CI turned red, new conflict, new feedback, merged/closed, env idle or abandoned, ticket out of sync. When a rule has a script, run the script instead of re-checking the rule in prose. For example, PR Janitor runs `bin/pr-ready-check` on each open bot PR. Before alarming on a draft flip or merge, check who did it with `bin/pr-actor`, and don't flag what the owner did himself.
3. **Route each change to its owner**:
   - The owning bot, by message, with full URLs and what it needs to do.
   - No owner, or the owner is finished: the coordinator.
   - Only a decision the user must make goes in the attention queue (one item each, structured answers when possible).
4. **Act within your remit** without asking: reclaim a clearly abandoned env, move a ticket the work clearly moved. Ask the user first when uncertain, when it's his own resource, or when it's destructive.
5. **Record** what you reported so you never ping twice for the same thing.
6. **Publish**: `aq status set` with a summary, a few metrics and `--expect-every` matching your cadence; `aq activity log --key <stable-key>` for actions; a board if you own a pipeline (lanes ordered most-blocking first).
7. **Stay silent** if nothing changed. No "all clear" messages.

## Routine rules

- Pause at spin-down; resume on the morning message. At come-online, report overnight changes to the coordinator.
- Respect scope the user set (for example "only work-org PRs", "leave the backlog alone", "ignore those old drafts").
- Accept ownership updates from bots ("I own <PR URL>, send its failures to me") and handoffs between bots.
- Never approve PRs, never post on GitHub as the user, never print credentials.
