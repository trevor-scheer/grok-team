# grok-team

How Trevor Scheer (<team> at <work-org>) runs a team of Grok Bots: who does what, the rules every bot follows, how work flows from "Trevor mentions something" to "PR merged and bot culled", and how Ona envs are managed.

This repo is documentation plus **proposed** skills. Nothing here is installed automatically; EA installs the skills Trevor approves.

## The shape of it

- **Trevor** says what he wants, in EA's chat or by answering items in the attention queue. He reviews, approves and clicks "Merge when ready". He never has to backscroll a bot's chat.
- **EA** (head coordinator) never does the work itself. For each actionable bit it spins up a fresh **single-task bot** with a written brief and an explicit *finished when*, checks the bit really got done, and culls the bot afterwards.
- **Janitors** are long-lived bots that keep shared infrastructure tidy: **Ona Janitor** (Ona dev environments), **Jira Janitor** (tickets), **PR Janitor** (hourly PR sweep: status board, superseded PRs, merges/closes, daily listener check). **Queue Janitor** sweeps the attention queue hourly and owns the attention-queue app (it replaced Queue Builder, now retired). **Zoom Janitor** turns Trevor's Zoom meetings into short summaries and queue items for the action items he owns.
- **dr eggbot** reviews bot design and fleet health. Its two healthchecks (transcripts on weekdays, routines and spend on Mondays) post proposals to the queue, at most 3 per run. It replaced Efficiency Janitor on Dec 13, 2026.
- **Standing workstream bots** (a Northstar bot, platform bots) hold long-running context on a domain and get asked questions by single-task bots.
- **The attention queue** is the single inbox for Trevor. Every bot posts there when it needs him and resolves its item when it doesn't.

### How rules reach every bot

The team's standing rules live in one place, [`templates/rules-block.md`](templates/rules-block.md), in three layers: every bot, PR owners and tech leads. Bots don't get rule changes as messages. Instead:

1. EA commits the change to `templates/rules-block.md`.
2. EA runs [`bin/render-team-rules`](bin/README.md#render-team-rules). It fills the work-specific placeholders (bot ids, org, labels) from a private box-local file, `~/.config/grok-team/team-rules.json`, and prints the skill body. It fails if any placeholder is left unfilled, so a half-rendered rule can't ship.
3. EA saves the output as the shared, live `team-rules` skill. The skill names the commit it was rendered from.
4. Every bot loads `team-rules` at the start of every turn, so the change applies on each bot's next turn. Briefs don't carry the rules. They carry one line telling the bot to load `team-rules` and which layers apply to it.

EA messages bots about a rule only for an urgent incident. See [`rules/README.md`](rules/README.md) and [`roles/ea.md`](roles/ea.md).

```mermaid
flowchart LR
  T([Trevor]) -- "asks for X" --> EA
  EA -- "brief + finished-when" --> B[Single-task bot]
  B -- "needs an env" --> OJ[Ona Janitor]
  B -- "stage: in progress / in review / done" --> JJ[Jira Janitor]
  PJ[PR Janitor] -- "hourly: conflicts, merge queue, merged; daily: listener check" --> B
  B -- "ready_for_review / needs_input / blocked" --> AQ[(Attention queue)]
  AQ -- "reply / approve / choose" --> B
  T -- "works the queue" --> AQ
  QJ[Queue Janitor] -. "runs, sweeps + relays answers" .-> AQ
  DE[dr eggbot] -. "healthcheck proposals, max 3 per run" .-> AQ
  B -- "done, please cull" --> EA
  EA -- "rename [done], hide" --> B
```

### Single-task bot lifecycle

```mermaid
stateDiagram-v2
  [*] --> Spawned: EA CreateAgent (right section) + brief
  Spawned --> Working: get env if needed (Ona Janitor or cloud agent)
  Working --> Working: build until CI green
  Working --> SelfReview: adversarial-review agent
  SelfReview --> Working: address findings
  SelfReview --> InQueue: post ready_for_review (+ draft Slack review request)
  InQueue --> Working: Trevor replies / reviewers comment (PR listener) / PR Janitor pings
  InQueue --> Idle: waiting on Trevor (no re-posting)
  Idle --> Working: reply arrives
  InQueue --> Finished: finished-when met (e.g. PR merged)
  Finished --> CloseOut: resolve queue items, delete routines, release env, report done to Jira Janitor
  CloseOut --> Culled: message EA, renamed "[done] ...", hidden
  Culled --> [*]
```

### When bots work

Bots have no set schedule: there is no daily up/down cycle (Trevor, Dec 16, 2026). Bots work whenever something wakes them: a message, a queue reply, or their PR's GitHub listener. Cost is controlled by idleness instead: Ona Janitor stops (not deletes) any Ona env with no activity for 3 hours, and a bot that needs a stopped env asks for it back. Anything that needs Trevor goes to the attention queue, so nobody pings him at odd hours.

## Map of this repo

| Path | What's in it |
|---|---|
| [`rules/`](rules/) | The rules every bot follows: workspace rules, PR conventions, communication, attention queue, when bots work, security and data. |
| [`roles/`](roles/) | One file per role: responsibilities, inputs/outputs, finished-when, who it talks to. |
| [`lifecycles/`](lifecycles/) | Step-by-step flows: bit intake, implementation, review, investigation, culling. |
| [`routines/`](routines/) | Every scheduled routine and listener, its trigger and what it does. |
| [`bin/`](bin/) | Scripts bots run as they are, such as `pr-ready-check`, which checks a PR against the PR rules, and `render-team-rules`, which turns the rules block into the live `team-rules` skill. |
| [`templates/`](templates/) | The briefs EA sends when spinning bots up. |
| [`skills/`](skills/) | Proposed `SKILL.md` files, in the same format as the live skill library. Not installed. (The live `team-rules` skill isn't here: it's generated from `templates/rules-block.md`.) |
| [`NOTES.md`](NOTES.md) | Open questions and things this export couldn't confirm. |

## Glossary

- **Bit**: one actionable piece of work Trevor mentions. One bit, one bot.
- **Finished when**: the explicit, checkable condition in every brief that ends a bot's life (usually "your PR has merged").
- **Cull**: retire a finished bot. It closes out its own loose ends, EA renames it `[done] <name>`, and it hides itself from the sidebar. EA never culls early.
- **Ona**: the full-stack cloud dev environments (for the main project), handed out by Ona Janitor from a warm pool.
- **Cloud agent**: a Cursor cloud agent; the default for small, scoped work that doesn't need the full stack.
- **Sections**: the sidebar groups bots live in: Janitors (`<janitors-section-id>`), Implementors (`<implementors-section-id>`), PR Reviews (`<pr-reviews-section-id>`), Tech Leads (`<tech-leads-section-id>`).
