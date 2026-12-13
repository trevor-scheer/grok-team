# Standing workstream bots

Long-lived bots that own a domain rather than a single PR. They hold context, own a few long-running PRs, and answer questions from single-task bots. They follow the same rules (queue, PR conventions, work hours) and come online last in the morning.

## Northstar bot

- Owns the direction of a long-running migration or architecture effort: plans, design docs, and early draft PRs that introduce new building blocks.
- Hands PRs off to dedicated single-task bots when they need sustained driving to merge, with a full state handoff (branch, head, CI state, stacking constraints, pending labels).
- Asked by investigation and implementation bots for context on that effort.

## Platform bots

- Each owns one platform integration (for example a third-party service the stack depends on) and the related PRs: checks, reporting, keys and config.
- Hold Ona envs through Ona Janitor for their in-flight PRs and release them when those PRs merge.
- Asked for context when an investigation touches their platform.

## Janitors

The standing janitors (Ona, Jira, PR, Queue and [Zoom](zoom-janitor.md) Janitor) have their own role pages; see [`README.md`](README.md). [Queue Janitor](queue-janitor.md) replaced Queue Builder. Retro Janitor and then [Efficiency Janitor](efficiency-janitor.md) are retired; their meta duties now belong to [dr eggbot](dr-eggbot.md)'s healthchecks.

## Finished when

Never by default. If a standing bot's domain wraps up, EA asks Trevor whether to retire it.
