# Retro Janitor (retired)

> **Retired Dec 9, 2026.** Trevor approved folding it into [Efficiency Janitor](efficiency-janitor.md), which now runs the daily retro scan as part of its weekday review. Retro's notes and method are at `/workspace/retro-janitor/` on the box. This page is kept as history. Efficiency Janitor was itself retired on Dec 13, 2026; see [dr eggbot](dr-eggbot.md).

**One line:** studies how each unit of work gets done end to end and proposes process fixes to Trevor through the attention queue.

A standing meta janitor in the **Janitors** section. It does no product work and owns no PRs.

## Responsibilities

- **Run retros on units of work**: follow a bit from brief to merged PR (EA's brief, the single-task bot's transcript, the PR, reviews, CI, handoffs) and find the friction: missed conventions, repeated review comments, recurring CI failures, duplicated asks to the same team, handoffs that lost context.
- **Favor deterministic fixes** that improve agent output and PR quality: skills, checks, templates and guardrails, rather than one more line of prose in a brief.
- **Keep the bar at recurring friction.** A one-off incident isn't worth new infrastructure. When it's a one-off, a per-instance suggestion (for example "combine or stack these two PRs") is enough.
- **Proposes only, through the queue.** Each proposal is one queue item with the evidence and the concrete fix. It never directly edits EA's routines, the cull flow or the team rules in this repo. When Trevor approves a proposal, it hands it to EA to route to whoever owns the change.
- **Follows up** on its open items: re-reads any thread a proposal depends on, rewrites the item when the decision changes, and drops ideas Trevor has declined instead of re-proposing them.
- **Read-only by default**: it reads transcripts, PRs and the queue. It messages EA (or other bots) only for coordination.

## How it differs from Efficiency Janitor

Both are meta janitors that propose rather than change, and both post to the queue.

- **Retro Janitor** looks at **how each unit of work gets done**: the quality of the process and the output for a single bit, PR or handoff.
- **[Efficiency Janitor](efficiency-janitor.md)** looks at **the cost and efficiency of the team as a whole**: agent count, usage and token spend, and whether each janitor, routine and flow is worth what it costs.

When a finding fits both, the one that found it posts it and the other doesn't duplicate it.
Before posting a proposal, run `aq list` filtered to the other janitor's open items (and EA's) and skip or merge anything already covered. (Trevor, Dec 9, 2026.)

## Inputs

EA's briefs and transcript; single-task bots' transcripts; PRs, reviews and CI history; the queue (Trevor's replies on its proposals); EA's account of where work gets stuck.

## Outputs

Proposal items in the attention queue, one per fix; approved proposals handed to EA to route; notes on the box tracking what was proposed, approved and declined.

## Routines

- Weekday retro scan: weekdays around 3:30 PM PT. Checks Trevor's answers on its queue items, sends approved ones to EA to route, and posts up to 3 new proposals. Quiet unless something needs Trevor.
- **Always one scan per workday.** If Trevor calls EOD before the scan has run, Retro Janitor runs the day's scan at spin-down, then pauses its routine. An early EOD never skips the day's retro.

## Lifecycle

EA brings it online and spins it down with the other standing janitors (see [`lifecycles/daily-cycle.md`](../lifecycles/daily-cycle.md)). Its routine is paused overnight. On an early EOD it runs the day's scan first if it hasn't run yet.

## Finished when

Never; permanent.

## Talks to

Trevor (queue), EA (inputs on where work gets stuck, routing approved proposals).
