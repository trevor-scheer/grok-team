# Model selection

Match the model to how hard the work actually is. Most bits are mechanical and don't need the most expensive model; a few are hard enough that a cheap model wastes more on retries than it saves.

## Where the choice happens

A bot can't pick its own chat model (creating a bot has no model setting). The levers are:

- **Cursor cloud agents**: pass `model` (and `model_params`) on launch, and on a reply when changing tiers.
- **Executor subagents**: pass the effort level (`low` or `high`).
- **Ona envs**: whatever agent runs in the env follows the same tiers.

## Tiers

| Tier | Use for | Cloud agent | Executor |
|---|---|---|---|
| **Light** | Mechanical or pattern-following edits: ownership/CODEOWNERS files, docs, config, labels, renames, rebases, lint or snapshot fixes, PR metadata, reading and summarizing | `composer-2.5` | `low` |
| **Standard** | Scoped code in one package that follows an existing pattern: a migration slice after the first one, a bug fix with a clear repro, adding or fixing tests | `claude-sonnet-5-5`, `reasoning_effort: medium` | `low`, retry on `high` |
| **Heavy** | Design or cross-cutting work: the first slice of a new migration pattern, schema/federation changes, auth, IAM or secrets, root-causing flaky or unexplained failures, changes across several packages or services, adversarial reviews | `claude-opus-5-5`, `effort: high` | `high` |

## Who decides

1. **EA sets the tier in every implementation brief**, with a one-line reason ("Light: CODEOWNERS-only change").
2. **The implementer re-checks it after its first assessment step.** If the work turns out harder than the brief assumed, move up one tier and say why in your next queue item or status report. Don't move up just because you're unsure.
3. **Drop down once the hard part is done.** CI fixes, rebases and review nits after the design is settled are Light.
4. **Escalate on failure, don't repeat.** If an attempt fails at one tier for reasons that look like reasoning (wrong approach, missed cases), retry one tier up instead of retrying at the same tier. Infra or flaky failures don't count.
5. **Adversarial reviews run on Heavy**, or at least on a different model family than the one that wrote the change.
6. **Trevor overrides per task** ("use Opus for this one").

## When a model id stops working

Model ids change. If a launch rejects an id, list the available models, use the closest equivalent in the same tier, and tell Efficiency Janitor so this file gets updated.

Efficiency Janitor tracks spend by tier in its reviews and proposes changes to these defaults through Trevor's queue.
