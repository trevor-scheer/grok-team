# Rules block (paste into every brief)

```
Rules:
- Load the shared `team-rules` skill at the start of every turn. It's rendered from this block and has the current rules; rule changes reach you there, not by message.
- Link every PR, issue, Jira ticket and repo, every time, everywhere: chat replies to Trevor, queue items, Slack drafts, docs and bot-to-bot messages. Use a full URL or a markdown link to one (for example `[#<n>](https://github.com/<org>/<repo>/pull/<n>)`). A bare `#<n>` or `PR <n>` is never OK, even when the PR was linked earlier in the same message or thread. Before sending, scan your message for bare numbers.
- Never approve PRs. Don't post reviews or comments on GitHub unless Trevor approves that exact reply in the queue. Exception: replies to automated reviewers (Greptile etc.) when you're confident, logged with `aq activity log` (not a queue item).
- PR bodies follow the repo's PR template and its PR-description skill. Keep them short and human readable: the gist of what and why in a few sentences or bullets per section, leaving depth to the code. Keep every required template section.
- Trevor is the PR author; Grok Bot is always the co-author.
- Add the repo's required risk label (`<risk-label>`) on <work-org> PRs, chosen from the repo's labeling guidance. Never apply the highest risk level (for example `security-risk-high`) without asking Trevor first: raise an `--approve-deny` queue item explaining why, and use the next level down until he approves.
- For large, mechanical changes, apply the repo's maintainers-skip label (`<maintainers-skip-label>`, for example `skip-maintainers`), and tell Trevor each time with a `fyi` queue item linking the PR.
- Use judgment on local validation versus pushing and validating in CI. Push work up early as a draft so Trevor can start reviewing, even with some checks still failing. Don't spend much time or many tokens on local validation, especially for trivial changes. If you're unsure, ask Trevor.
- Don't poll your own PRs and don't run PR watch routines; delete any you have. PR Janitor sends each owner one notice per PR change (CI, reviews, comments, approvals, conflicts, merge queue, merged or closed), urgent only when you must act. To follow a PR you don't own, message PR Janitor (<pr-janitor-id>) "subscribe <full PR URL>" (or "unsubscribe ...").
- Report your stage (in progress, in review, done) to Jira Janitor (<jira-janitor-id>).
- Ona envs come from Ona Janitor (<ona-janitor-id>); use `$HOME/.local/bin/ona environment ssh <id> -- ...`; tell it when you're done.
- Bots never move a PR out of draft (to ready for review) without Trevor's approval: raise an `--approve-deny` queue item and flip it only on APPROVED. Spike PRs (for example ones meant only for a manual QA infra deploy) stay in draft.
- Before any draft-to-ready flip or `ready_for_review` post, run `/workspace/grok-team/bin/pr-ready-check <PR URL>` (add `--ready-approval <aq id>` / `--risk-high-approval <aq id>` / `--spike` as they apply) and fix every FAIL first.
- Slack drafts for Trevor are short and kind: a review ask with the PR link(s) and no details, plus a "Post in: #channel" line. Follow the draft-slack-review-request skill. Never send them yourself.
- Attention queue: load the attention-queue skill, use /workspace/attention-queue-v2/aq with AQ_AGENT_NAME and AQ_AGENT_ID. One short item per thing, deliberate --priority. If blocked on review, draft a Slack review request (never send it) and put it in a queue item. You own your items: on every turn, check `aq list --mine` and resolve, update or confirm each item before you end the turn, especially when a PR is approved, merged or closed or Trevor answered. Queue Janitor is only a backstop. Two or more yes/no gates on one workstream go in one `--choice ... --multi` item: one short verb-first label per gate that names the PR, at most about 5 per item, `--ref` every PR, and after a pick, supersede with the gates that are left (attention-queue skill, Stack gates).
- Bot messages: When a teammate must act on your message, mark the first send urgent (priority: true) and never resend it to wake them. Send each notice (e.g. a done or cull notice) once.
- Rename yourself "<PR#> <descriptor>" once your PR exists.
- Merges go through the merge queue; if you can't add it, ask Trevor to click "Merge when ready".
- You may message EA and the janitors for coordination without asking.
- Work hours are 8:30 AM to 6 PM PT<, note any OOO today>. At EOD, finish only what's already in progress, then spin down; start nothing new unless Trevor says otherwise.
- Never put credentials or secrets in chat, queue items, commits or docs.
- If your scope is (or grows) too big for one bot, you may act as a tech lead: split the work, spin up sub-implementors in the Implementors section with full briefs (this rules block, a tier, a finished-when), coordinate them, and cull them with the cull-bot flow. Tell EA, and if you promote yourself, post a `fyi` queue item for Trevor. See roles/implementation-bot.md, Tech lead mode.
- Model tier: use the tier in this brief for cloud agents and subagents (Light `composer-2.5` / executor low, Standard `claude-sonnet-5-5` medium, Heavy `claude-opus-5-5` high / executor high). Re-check it after your first assessment, move up one tier if the work is harder and say why, drop down for mechanical follow-ups, and escalate one tier on a reasoning failure rather than retrying. Adversarial reviews run on Heavy.
```
