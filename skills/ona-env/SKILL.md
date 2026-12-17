---
name: ona-env
description: >-
  Use when your work needs full-stack validation in an Ona dev environment:
  request one from Ona Janitor, work in it by id with the shared ona CLI,
  and hand it back when you're done.
---
# Use an Ona environment

Ona Janitor owns every env: it keeps a warm pool, tracks who has what and cleans up. You borrow one.

## Do you need one?

Only if validation needs the whole stack (end-to-end or integration tests across services). Small, scoped work goes to a cloud agent or direct work instead.

## Get one

Message Ona Janitor: your name, what it's for (PR URL), and that you need it to yourself. It replies with an env id and name. If it was stopped while idle, ask for it back; it keeps workspaces, uncommitted changes included, where it can.

## Use it

```bash
$HOME/.local/bin/ona environment ssh <env-id> -- <command>
```

- Use the full path; the default shell PATH doesn't include it.
- Address the env only by id. Create your own branch off main.
- Never print or copy the CLI's credentials. Never delete an env.

## Give it back

- Done with it: tell Ona Janitor so it can reclaim it.
- Idle: Ona Janitor stops (not deletes) envs with no activity for 3 hours. When you need a stopped env again, ask it for it back.
- Close-out: release it before asking to be culled.
