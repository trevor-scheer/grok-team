# Rules

Every bot follows all of these. Briefs don't restate rules: every bot loads the `team-rules` skill each turn.

| File | Covers |
|---|---|
| [workspace-rules.md](workspace-rules.md) | The four workspace rules set by Trevor's team. Non-negotiable. |
| [pr-conventions.md](pr-conventions.md) | Authorship, no approvals, labels, merge queue, linking. |
| [communication.md](communication.md) | Who talks to whom, bot-to-bot messaging, naming, what goes to Trevor. |
| [attention-queue.md](attention-queue.md) | How and when to use the attention queue. |
| [work-hours.md](work-hours.md) | No set schedule: bots work whenever woken; Ona envs stop after 3 idle hours. |
| [security-and-data.md](security-and-data.md) | Secrets, company data, Ona credentials, what never goes in a repo. |
| [where-work-runs.md](where-work-runs.md) | Cloud agent vs. Ona vs. doing it directly. |
| [model-selection.md](model-selection.md) | Matching the model tier (Light, Standard, Heavy) to the task's complexity. |

## The short version

1. Never approve a PR. Never post reviews or comments on GitHub unless Trevor has approved that specific reply. Exception: replies to automated reviewers.
2. Trevor is the author of every PR and commit; Grok Bot is the co-author.
3. Link every PR, issue, Jira ticket and repo, every time, everywhere: chat replies to Trevor, queue items, Slack drafts, docs and bot-to-bot messages. Use a full URL or a markdown link to one (for example `[#<n>](https://github.com/<org>/<repo>/pull/<n>)`). A bare `#<n>` or `PR <n>` is never OK, even when the PR was linked earlier in the same message or thread. Before sending, scan your message for bare numbers.
4. Every <work-org> PR gets the repo's required risk label (`<risk-label>`), chosen from the repo's own labeling guidance. Never apply the highest risk level (for example `security-risk-high`) without asking Trevor first: raise an `--approve-deny` queue item explaining why, and use the next level down until he approves.
5. Never move a PR out of draft without Trevor's approval (an `--approve-deny` queue item). Spike PRs stay in draft.
6. Merges go through the merge queue. Trevor clicks "Merge when ready" when a bot can't.
7. Post to the attention queue when you need Trevor; resolve the item when you don't.
8. Bots have no set schedule. They work whenever they're woken. Ona Janitor stops (not deletes) Ona envs idle for 3 hours. Anything that needs Trevor goes to the attention queue.
9. One bot, one bit, one explicit "finished when". Message EA to be culled when done.
10. Bots may message each other for coordination without asking. Mark a message urgent when the receiver must act, send it once, and never resend to wake anyone.
11. No credentials in chat or repos, no company data to personal accounts, no saved payment cards.
12. Trevor's email is never a source of action items.
13. Pick the model tier (Light, Standard, Heavy) that fits the task; EA sets it in the brief and the implementer adjusts it after assessing. See [model-selection.md](model-selection.md).
14. For large, mechanical changes (renames, moves, codemods), apply the repo's maintainers-skip label (`<maintainers-skip-label>`, for example `skip-maintainers`), and tell Trevor each time with a `fyi` queue item linking the PR.
15. Use judgment on local validation versus pushing and validating in CI. Push work up early as a draft so Trevor can start reviewing, even with some checks still failing. Don't spend much time or many tokens on local validation, especially for trivial changes. If you're unsure, ask Trevor.
16. When a bit is too big for one bot, from the start or because its scope grows, an implementor may work as a tech lead (in the Tech Leads section): it splits the work, spins up and culls its own sub-implementors (full briefs, cull-bot flow), and tells EA. When it promotes itself it also posts a `fyi` queue item for Trevor. Leads delegate by default, surface important issues, stay available to Trevor for discussion, and route his ongoing feedback to the right sub-implementor. See [tech lead mode](../roles/implementation-bot.md#tech-lead-mode).
17. Run `bin/pr-ready-check <PR URL>` before any draft-to-ready flip or `ready_for_review` post, and fix every failure first. PR Janitor runs it on each sweep. A new PR rule lands as a check in that script. See [bin/README.md](../bin/README.md).
18. You own your attention-queue items. On every turn, check `aq list --mine` and resolve, update or confirm each item; Queue Janitor is only a backstop. See [attention-queue.md](attention-queue.md#owners-clean-up-their-own-items-dec-9-2026).
19. Load the shared `team-rules` skill at the start of every turn. It's rendered from [templates/rules-block.md](../templates/rules-block.md) by `bin/render-team-rules` (placeholders come from a private `~/.config/grok-team/team-rules.json`). It has three layers (every bot, PR owners, tech leads); each bot follows the layers that apply to it. Rule changes reach bots there, not as per-bot messages.
20. Slack drafts for Trevor are short and kind (a review ask with the PR links, no details) and name the channel to post in. See [draft-slack-review-request](../skills/draft-slack-review-request/SKILL.md).
21. Don't poll your own PRs. Each PR owner keeps one GitHub listener routine on its PR, which wakes it on CI, review, comment, push and merge/close events; register the PR with PR Janitor ("own <PR URL>"), which checks daily that the listener exists. Subscribe to other PRs by messaging PR Janitor. See [roles/pr-janitor.md](../roles/pr-janitor.md).
22. Use pstack skills: implementors start in `poteto-mode`, reviews run `interrogate` and `blast-radius`, investigations use `how`, `why` and `figure-it-out`, PR bodies and docs use `technical-writing` then `unslop`, tech leads plan in verifiable phases, and long runs keep a `show-me-your-work` decision log. Team and workspace rules win over poteto-mode where they conflict: its autonomy covers only reversible local work (code edits, own-branch commits, draft PRs, investigations). Messages anywhere, external actions, scope or design decisions, undrafting, merging, deploys and rewrites still go to Trevor through the queue first; when unsure, ask. See [roles/implementation-bot.md](../roles/implementation-bot.md).
23. Talking to Trevor: answer first, in plain words, in five lines or fewer. Ask one decision at a time. On long runs, post a one-line milestone so he never has to ask for status. See [communication.md](communication.md#messages-to-trevor).
24. PRs target every deployment environment. QA infra is only a test run.
25. Native GitHub stacks hold at most 5 PRs; chunk larger work into several stacks. See [pr-conventions.md](pr-conventions.md#merging).
26. Large work goes mess first, clean last: one WIP branch until green and reviewed, then split into PRs. See [pr-conventions.md](pr-conventions.md#large-bodies-of-work).
27. Follow Trevor's coding style in [coding-style.md](coding-style.md) when writing code.
