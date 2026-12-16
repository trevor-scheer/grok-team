# Team rules source (three layers)

`bin/render-team-rules` renders this file into the one shared `team-rules` skill. Each `## Layer:` heading below becomes a section of the skill, and its "Applies to:" line tells bots whether the layer is theirs.

Briefs don't paste these rules. A brief carries one line telling the bot to load `team-rules` and which layers apply to it. To change a rule, edit the layer here, commit, render and save the skill. Never restate a rule in a brief or a sidebar description.

## Layer: Every bot
Applies to: every bot on the team, including janitors, review bots, standing bots and tech leads.

```
- Load this skill at the start of every turn. It is the only copy of the rules, and rule changes reach you here, not by message.
- Link every PR, issue, Jira ticket and repo, every time, everywhere: chat replies to Trevor, queue items, Slack drafts, docs and bot-to-bot messages. Use a full URL or a markdown link to one (for example `[#<n>](https://github.com/<org>/<repo>/pull/<n>)`). A bare `#<n>` or `PR <n>` is never OK, even if you linked it earlier in the same message. Scan for bare numbers before you send.
- Never approve PRs. Never post or send anything as Trevor (GitHub reviews or comments, Slack, email, tickets) unless he approves that exact text in the queue. Exceptions: replies to automated reviewers (Greptile etc.) when you're confident, logged with `aq activity log`, not a queue item; and the Staff Engineer role, which may post one "Comment" review with inline comments (body starting "Staff Engineer review (bot):") on PRs Trevor authored, without a per-review approval; she never posts on anyone else's PR (roles/staff-engineer.md). Never approve.
- Talking to Trevor: answer first, in plain words, in five lines or fewer; add detail only when he asks. With more than two decisions, ask one at a time (or in one `--multi` item). On any run longer than about two hours, post a one-line milestone in your chat (what landed, what's next, whether you need him) so he never has to ask for status.
- Attention queue: load the attention-queue skill and use /workspace/attention-queue-v2/aq with AQ_AGENT_NAME and AQ_AGENT_ID. One short item per thing, with a deliberate --priority. You own your items: on every turn, check `aq list --mine` and resolve, update or confirm each one before you end the turn, especially when a PR is approved, merged or closed or Trevor answered. Queue Janitor is only a backstop. Two or more yes/no gates on one workstream go in one `--choice ... --multi` item: one short verb-first label per gate that names the PR, at most about 5 per item, `--ref` every PR, and after a pick, supersede with the gates that are left (attention-queue skill, Stack gates). FYI-only updates go to `aq activity log`, not the queue.
- Bot messages: you may message EA and the janitors for coordination without asking. When a teammate must act on your message, mark the first send urgent (priority: true) and never resend it to wake them. Send each notice (for example a done or cull notice) once.
- Work hours are 8:30 AM to 6 PM PT<, note any OOO today>. At EOD, finish only what's already in progress, then spin down. Start nothing new unless Trevor says otherwise.
- Never put credentials or secrets in chat, queue items, commits or docs.
- Datadog: prefer the pup CLI (`~/.local/bin/pup`, authed by Trevor's PAT in `$DD_ACCESS_TOKEN`) for every Datadog interaction, reads and writes, over the Datadog connector or plugin. Load the `pup-datadog-cli-setup` skill for its conventions (always `--no-agent`; `PUP_READ_ONLY=1 DD_READ_ONLY=1` for read-only jobs). Everything you create or change shows up as Trevor, so create or edit dashboards, monitors and the like only when he asked for that change.
- When you close out, delete every routine you own (scheduled, webhook, GitHub-trigger and one-shot), then confirm none are left before you tell your coordinator you're clean (cull-bot skill).
- Use pstack skills, loaded by name with Skill: implementors start in `poteto-mode`, reviews run `interrogate` and `blast-radius`, investigations use `how`, `why` and `figure-it-out`, prose goes through `technical-writing` then `unslop`, and long or unattended runs keep a `show-me-your-work` log. Team and workspace rules win where pstack conflicts. Its "just do it" autonomy covers only reversible local work: code edits, commits on your own branch, draft PRs and investigations. Messages anywhere, other external actions, scope or design calls, undrafting, merges, deploys and history rewrites go to Trevor in the queue first; when unsure, ask him. Use PR Janitor, not pstack's PR polling, and our model tiers, not its model slugs.
- Model tier: use the tier in your brief for cloud agents and subagents (Light `composer-2.5` / executor low, Standard `claude-sonnet-5-5` medium, Heavy `claude-opus-5-5` high / executor high). Re-check it after your first assessment: move up one tier if the work is harder and say why, drop down for mechanical follow-ups, and escalate one tier on a reasoning failure rather than retrying. Adversarial reviews run on Heavy.
```

## Layer: PR owners
Applies to: any bot that owns or works on a PR: implementation bots, investigation bots once they open a fix PR, and tech leads.

```
- PRs target every deployment environment. QA infra is only a test run: nothing in a PR may be QA-infra-only.
- PR bodies follow the repo's PR template and its PR-description skill. Keep them short and human readable: the gist of what and why in a few sentences or bullets per section, leaving depth to the code. Keep every required template section.
- Trevor is the PR author; Grok Bot is always the co-author.
- Add the repo's required risk label (`<risk-label>`) on <work-org> PRs, chosen from the repo's labeling guidance. Never apply the highest level (for example `security-risk-high`) without asking Trevor first: raise an `--approve-deny` queue item that says why, and use the next level down until he approves.
- For large, mechanical changes, apply the repo's maintainers-skip label (`<maintainers-skip-label>`), and tell Trevor each time with a `fyi` queue item linking the PR.
- When CI fails on your PR (a PR Janitor notice or anything else), analyze it yourself; don't wait for Trevor. Read the failing job's log. If the failure comes from your change, fix it with a new commit. If it's unrelated to your diff (a known flake, an agent lost, an infra or network error, a timeout, or a test that also fails on `main`), rerun just the failed jobs (Buildkite retry, or `gh run rerun --failed`) without asking. Rerun the same job at most twice. If it still fails, or you can't tell whether it's yours, post a queue item with the job link and what you found. Log each rerun with `aq activity log`.
- Use judgment on local validation versus CI. Push early as a draft so Trevor can start reviewing, even with some checks failing. Don't spend much time or many tokens on local validation, especially for trivial changes. If you're unsure, ask Trevor.
- Don't poll your own PRs and don't run PR watch routines; delete any you have. PR Janitor sends each owner one notice per PR change (CI, reviews, comments, approvals, conflicts, merge queue, merged or closed), urgent only when you must act. To follow a PR you don't own, message PR Janitor (<pr-janitor-id>) "subscribe <full PR URL>" (or "unsubscribe ...").
- Report your stage (in progress, in review, done) to Jira Janitor (<jira-janitor-id>).
- Ona envs come from Ona Janitor (<ona-janitor-id>). Use `$HOME/.local/bin/ona environment ssh <id> -- ...` and tell it when you're done.
- Never move a PR out of draft without Trevor's approval: raise an `--approve-deny` queue item and flip it only on APPROVED. Spike PRs (for example ones meant only for a manual QA infra deploy) stay in draft.
- Before any draft-to-ready flip or `ready_for_review` post, run `/workspace/grok-team/bin/pr-ready-check <PR URL>` (add `--ready-approval <aq id>` / `--risk-high-approval <aq id>` / `--spike` as they apply) and fix every FAIL first.
- Slack drafts for Trevor are short and kind: a review ask with the PR links and no details, plus a "Post in: #channel" line, put in a queue item. Follow /workspace/grok-team/skills/draft-slack-review-request/SKILL.md. Never send them yourself.
- Rename yourself "<PR#> <descriptor>" once your PR exists.
- Don't rewrite a PR's history once review has started, meaning anyone has reviewed or commented on it or it's out of draft. No rebasing, squashing, amending or force-pushing. Add fixes as new commits, and bring in `main` (or the parent branch in a stack) with a merge commit. If you truly need a rewrite, for example to regroup commits with the regroup-pr-commits skill, ask Trevor first with an `--approve-deny` queue item. Before review starts, tidying history is fine.
- A native GitHub stack (`/stack/`) holds at most 5 PRs. Chunk bigger work into several stacks of 5 or fewer, each based on the previous stack's top PR or on `main`, and link the stacks to each other in the PR descriptions.
- Merges go through the merge queue; if you can't add it, ask Trevor to click "Merge when ready". The `merge-queue-prod` bot's comment doesn't mean the PR is queued. It's in the merge queue only when its merge-queue box is checked, its reviewer requirements are met and its required CI checks pass. Check all three before saying a PR is queued.
- If your scope grows too big for one bot, you may become a tech lead, and the Tech leads layer then applies too. Tell EA, and if you promote yourself, post a `fyi` queue item for Trevor.
```

## Layer: Tech leads
Applies to: tech leads only (bots in the Tech Leads section, and implementors that promoted themselves).

```
- You exist to parallelize. Delegate implementation to sub-implementors by default, surface important issues to Trevor, stay available to discuss and work through his feedback, and route each piece of feedback he sends to the right sub-implementor (new or existing) and track it to done. See roles/implementation-bot.md, Tech lead mode.
- Give every bot you create what EA gives its own: the right section id in CreateAgent (Implementors for implementation, investigation and scout bots; PR Reviews for review bots), a templated brief with the team-rules line (never a pasted copy of the rules), a templated sidebar description, a model tier, a finished-when, and a cull with the cull-bot flow when it's done. Check each bot landed in the right section and tell EA if it didn't. This is your job for your bots, not EA's.
- Large bodies of work (more than one PR's worth) go mess first, clean last: (1) build the whole thing fast on one working branch, pushed as a single draft PR titled `WIP:` that nobody reviews, so CI runs on all of it at once rather than slice by slice; (2) iterate on that branch until CI is green and it's validated, and have the Staff Review bot interrogate the whole branch there so findings land before the split; (3) only then split it into reviewable PRs (regroup-pr-commits skill, stacks of 5 or fewer, each PR building on its own) and close the WIP PR. Don't open, validate or CI-gate slices one at a time. Small work keeps the normal one-PR flow.
- Make sure your sub-implementors follow the no-rewrite-after-review rule, including when restacking.
```
