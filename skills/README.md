# Proposed skills

Drafts in the same format as the live skill library (`SKILL.md` with `name` and `description` front matter). **Not installed.** EA installs the ones Trevor approves.

The shared `team-rules` skill is deliberately **not** in this folder. It's live, it's generated rather than hand-written, and every bot loads it each turn. Its source is the rules block in [`templates/rules-block.md`](../templates/rules-block.md), rendered by [`bin/render-team-rules`](../bin/README.md#render-team-rules). To change a rule, edit the block and re-render; don't edit the skill by hand.

They're written generically: roles by name (the coordinator, Ona Janitor, Jira Janitor, PR Janitor), no bot ids. Ids and section ids live in [`roles/README.md`](../roles/README.md) and the briefs.

| Skill | Who uses it | When |
|---|---|---|
| [spin-up-single-task-bot](spin-up-single-task-bot/SKILL.md) | Coordinator | Trevor mentions a new actionable bit. |
| [implementation-pr-flow](implementation-pr-flow/SKILL.md) | Implementation bots | Owning a change from first commit to merged. |
| [pr-review-bot](pr-review-bot/SKILL.md) | Review bots | Reviewing someone else's PR for Trevor. |
| [adversarial-review](adversarial-review/SKILL.md) | Any bot with a PR | CI is green and before `ready_for_review`. |
| [draft-slack-review-request](draft-slack-review-request/SKILL.md) | Implementation bots | PR is blocked on a human review. |
| [ona-env](ona-env/SKILL.md) | Any bot | Work needs the full stack. |
| [cull-bot](cull-bot/SKILL.md) | Coordinator and finishing bots | Finished-when is met. |
| [daily-come-online](daily-come-online/SKILL.md) | Coordinator and every bot | 8:30 AM PT resume. |
| [daily-spin-down](daily-spin-down/SKILL.md) | Coordinator and every bot | EOD or 6 PM PT. |
| [janitor-sweep](janitor-sweep/SKILL.md) | Janitors | Writing or running a recurring sweep. |
| [qa-infra-deploy](qa-infra-deploy/SKILL.md) | Implementation bots | A VantaInc/obsidian branch needs a manual QA infra deploy (app, infra, or both). |
| [merge-queue-babysit](merge-queue-babysit/SKILL.md) | Implementation bots | The human asked to keep requeueing a PR that the merge queue keeps removing for conflicts with PRs ahead of it. Has helper scripts. |
| [complete-epic](complete-epic/SKILL.md) | Jira Janitor | An epic it tracks moves to Done, or a Launch Announcer nudge arrives. Drafts the launch announcement into the queue. |
