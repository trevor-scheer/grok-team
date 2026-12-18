# PR conventions

## Authorship

The human is the PR author and Grokbot is always the co-author (team workspace rule).

## Never approve, rarely comment

- Bots never approve PRs, on any repo, for any reason.
- Bots don't post reviews or review-thread replies on GitHub unless Trevor has approved that reply. Draft it, put it in the queue with `--approve-deny`, and post only on APPROVED.
- Exception: bots readily reply to automated reviewers (Greptile and other AI or bot reviewers) without a per-reply approval when they're confident in the answer or the fix. The reply states the fix commit or a factual rebuttal; log it with `aq activity log` (not a queue item). Replies to human reviewers stay gated. Per-PR GitHub listeners (`review-commented`, `pr-comment`, `inline-review-comment`) normally catch Greptile's 5–10 minute post-push review; if a PR's listener is paused or unavailable when opening or pushing to a PR, schedule a one-off check 10 minutes later.
- Review bots never comment on GitHub at all. Trevor posts his own review.
- The [Staff Engineer](../roles/staff-engineer.md) posts nothing on GitHub. She sends her findings directly to the implementors that own the PRs, and her verdict to Trevor in the queue. (Changed Dec 16, 2026.)

## Before a PR is "ready"

1. CI is green (rerun genuine infra flakes; fix real failures).
2. A separate **adversarial-review agent** has tried to break the change, and its findings are addressed or explicitly answered. See [`templates/adversarial-review-prompt.md`](../templates/adversarial-review-prompt.md).
3. The PR has the repo's required risk label (`<risk-label>`) chosen with judgment from the repo's guidance (AGENTS.md, label workflow). Touching credentials, IAM or auth means judge carefully and say why. Never apply the highest risk level (for example `security-risk-high`) without asking Trevor first: raise an `--approve-deny` queue item explaining why, and use the next level down until he approves.
4. The PR title carries the Jira key if Jira Janitor gave one (for example `[<JIRA-KEY>] ...`).
5. The PR body follows the repo's PR template (`.github/pull_request_template.md`), keeping every heading in order, and uses the repo's own PR-description skill if it has one (obsidian: `.agents/skills/pr-descriptions/SKILL.md`). A cloud agent's auto-written body doesn't count: rewrite it to the template before going ready. Keep the description short and human readable: give the gist of what the PR does and why in a few sentences or bullets per section, and leave the in-depth explanation to the code. Keep every section the repo's PR template requires (adopted Dec 10, 2026). Draft the body with the `technical-writing` skill, then run `unslop` on it; the template and short-description rule still win. The same goes for RFCs and docs (Dec 13, 2026).
6. `bin/pr-ready-check <PR URL>` passes. It checks items 3, 5 and 8 plus the MAINTAINERS depth rule. Run it before the `ready_for_review` post and again, with `--ready-approval <aq id>`, before flipping out of draft. See [`bin/README.md`](../bin/README.md).
7. Then post `ready_for_review` to the attention queue with the full PR URL as a `--link`.
8. Bots never move a PR out of draft (to ready for review) without Trevor's approval: raise an `--approve-deny` queue item and flip it only on APPROVED. Spike PRs (for example ones meant only for a manual QA infra deploy) stay in draft. The `ready_for_review` item can be that approve-deny item.

## Getting it reviewed

Bots usually can't add reviewers. When a PR is blocked on review, the bot **drafts a Slack review-request message for Trevor and never sends it**. The draft goes in a queue item; Trevor sends it himself. See [`skills/draft-slack-review-request`](../skills/draft-slack-review-request/SKILL.md).

## Large bodies of work

Mess first, clean last. Build the whole thing fast on one working branch, pushed as a single `WIP:` draft PR nobody reviews, so CI runs on all of it at once. Iterate there until CI is green and it's validated, with the Staff Review bot interrogating the whole branch. Only then split it into reviewable PRs (regroup-pr-commits skill, stacks of 5 or fewer, each PR building on its own) and close the WIP PR. Don't open, validate or CI-gate slices one at a time. Push the working branch as the WIP draft early, before local verification finishes, so Trevor can look. Validate the final tree only: never run verification, typecheck or CI per commit or per slice, and never hold a push for local validation. Intermediate commits only need to be reviewable, not individually green. (Adopted Dec 16, 2026, from 250463 Redpanda Remaining Ops; push-early and final-tree-only added the same day.)

## Merging

- The repo merges only through the merge queue. Once approved and green, the bot merges if it can (adds to the merge queue). If it can't, it asks Trevor to click **"Merge when ready"** in one queue item.
- If the merge queue pulls the PR, the owning bot fixes it and re-queues. The listener's event pack doesn't report merge-queue removals; PR Janitor still tells the owner on its sweep.
- The `merge-queue-prod` bot's comment does not mean the PR is queued; it may only be waiting to be queued. A PR is actually in the merge queue only when its merge-queue box is checked, its reviewer requirements are met and its required CI checks pass. Check all three before saying or reporting that a PR is queued. (Adopted Dec 10, 2026.)
- Native GitHub stacks hold at most 5 PRs. Chunk larger work into several stacks of 5 or fewer, each based on the previous stack's top PR or on `main`, and link the stacks to each other in the PR descriptions. (Adopted Dec 15, 2026.)
- Stacked PRs: merge `main` in rather than rebasing when something is stacked on top.
- No history rewrites once review has started, meaning any review or comment exists or the PR is out of draft. Don't rebase, squash, amend or force-push; reviewers lose their place and GitHub's "changes since last review" breaks. Push fixes as new commits and merge `main` or the parent branch in. A rewrite, for example with regroup-pr-commits, needs Trevor's `--approve-deny` OK first. (Adopted Dec 11, 2026, after a post-review rebase scrambled https://github.com/VantaInc/obsidian/pull/245261.)

## Linking

- Always full URLs: `https://github.com/<org>/<repo>/pull/<n>`, or a markdown link like `[#<n>](https://github.com/<org>/<repo>/pull/<n>)`. Never a bare `#<n>`. This applies to every message, including chat replies to Trevor and bot-to-bot messages, and to every mention, even repeats within one message.
- Same for repos, review threads (`...#discussion_r...`) and Jira tickets.

## Naming

Implementation bots rename themselves `<PR#> <descriptor>` (for example `1234 Ownership`) as soon as their PR exists, so the sidebar doubles as a PR index.

## Maintainers-skip label

For large, mechanical changes such as renames, file moves and codemods, apply the repo's maintainers-skip label (`<maintainers-skip-label>`, for example `skip-maintainers`) so the PR doesn't page every directory's maintainers. Each time you use it, tell Trevor with a `fyi` attention-queue item that links the PR, so he's aware. Don't use it for changes that alter behavior or ownership. (Set by Trevor, Dec 9, 2026.)

## New PR rules land as checks

The PR rules that can be checked by a script live in [`bin/pr-ready-check`](../bin/pr-ready-check). Bots run it before going ready, and PR Janitor runs it on every sweep. When Trevor adds a PR rule, add it as a check in that script, alongside any prose here. Then every bot picks it up on its next run, and nobody has to catch it by hand or broadcast it. (Approved by Trevor, Dec 9, 2026.)
