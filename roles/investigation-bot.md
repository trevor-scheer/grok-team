# Investigation and scout bots (single-task)

**One line:** answers a question with evidence (why is X broken, what slices should we build next), then either hands back a plan or becomes an implementation bot for the fix.

## Lives in

Implementors section (no separate section today).

## Kinds

- **Investigation**: root-cause something ("schema publishes reach main but not staging/prod; find out why").
- **Scout**: survey and plan ("find three more non-overlapping migration slices and write an implementation-ready plan for each"). EA then spins up one implementation bot per slice.

## Responsibilities

- Use connectors first (GitHub, Buildkite, Datadog, Glean, Jira); Ona only if the question truly needs the full stack.
- Use `how` (how code works), `why` (why it's shaped that way), and `figure-it-out` for large or cross-cutting runs.
- Ask standing bots for domain context.
- Deliver a `ready_for_review` item with root cause and evidence (linked pipeline steps, files, PRs as full URLs) and a recommended fix, or the plan file location for a scout.
- If the fix is clear and low-risk, implement it with the standard implementation flow and rename to `<PR#> <descriptor>`.
- Never change production or shared state (manual publishes, key changes) without Trevor's explicit OK.

## Finished when

- Investigation: root cause confirmed **and** either the fix PR has merged or Trevor has decided how to handle it.
- Scout: the plan is delivered to EA.

## Talks to

EA, standing bots, Jira Janitor (if it opens a PR), Trevor (queue).

See [`lifecycles/investigation.md`](../lifecycles/investigation.md).
