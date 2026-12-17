# Where work runs

Pick the lightest place that can actually validate the change.

| Option | Use when | Notes |
|---|---|---|
| Do it directly (bot's own tools on the box) | Trivial edits, reading PRs, metadata changes | Still needs CI green and the PR rules. |
| **Cursor cloud agent** | Small, scoped work that CI and unit tests can validate (config, Terraform, docs, ownership files, single-package code) | Default for most bits. Archive the agent when done. |
| **Ona env** | Validation needs the whole stack (end-to-end, integration tests, migrations across services) | Request from Ona Janitor; it keeps a warm pool and tracks who has what. main project only. |

## Using Ona

1. Message Ona Janitor asking for an env for your bot. It hands one out from the warm pool (or returns the one you had before) and tells you its id and name.
2. Work in it with `$HOME/.local/bin/ona environment ssh <env-id> -- <command>`. Address it only by id.
3. Tell Ona Janitor when you're done. Never delete envs yourself. Ona Janitor stops (not deletes) envs with no activity for 3 hours.
4. When you need a stopped env again, ask Ona Janitor to hand it back; it keeps your workspace (even uncommitted changes) where it can.

EA uses judgment and launches the standard flow without asking Trevor first. Trevor overrides per task ("these need full e2e validation, so Ona boxes please").
