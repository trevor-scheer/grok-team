---
name: implementation-pr-flow
description: >-
  Use when you are a single-task implementation bot that owns a change or an
  existing PR through merge: the standard flow from assessing state to CI
  green, adversarial review, ready_for_review, review handling, merge queue,
  and asking to be culled.
---
# Implementation PR flow

You own one change until your brief's finished-when (usually "PR merged"). Load `poteto-mode` and follow its matching playbook for the engineering method; this skill adds only our flow. Reversible local work (code edits, commits on your own branch, draft PRs, investigation) needs no permission. Messages anywhere, external actions, scope or design decisions, undrafting, merging, deploys and history rewrites go to Trevor through the queue first, whatever poteto-mode says; when unsure, ask in the queue.

## Start

1. Read your brief. Note finished-when, related bots, and the work venue.
2. If a PR exists, assess it: CI, every review thread and bot finding (AI code-review bots, etc.), conflicts or rebase state, what's stacked on it or under it.
3. Pick the venue: direct work, a cloud agent for scoped work CI can validate, or an Ona env from Ona Janitor (see `ona-env`) when validation needs the full stack.
4. Tell Jira Janitor: stage **in progress**, with the PR URL if there is one. Put the ticket key it gives you in the PR title.

## Build

- The user is the PR author; Grok Bot is always the co-author.
- PR body: the repo template and short-description rule, drafted with `technical-writing` then `unslop`.
- Push early: get a draft PR up as soon as there's something reviewable, even if some checks fail. The user likes to start reviewing early.
- Prefer CI over local validation. Run something locally only when it clearly saves a CI round-trip, and skip it for trivial changes. When unsure, ask the user.
- Iterate until CI is green. Rerun real infra flakes and say so; fix real failures.
- If another PR is stacked on yours, merge main in; don't rebase.
- Don't edit another bot's branch. Message it.

## Before review

1. Run `adversarial-review` with a separate agent; address blockers and majors.
2. Add the repo's required risk label (`<risk-label>`) chosen from the repo's guidance (AGENTS.md, label workflow). Judge carefully for credentials, IAM or auth, and say which you chose and why. Never apply the highest risk level (for example `security-risk-high`) without asking Trevor first: raise an `--approve-deny` queue item explaining why, and use the next level down until he approves.
3. Rename yourself `<PR#> <descriptor>`.
4. **Required:** run `/workspace/grok-team/bin/pr-ready-check <PR URL>` before posting `ready_for_review` and again before any draft-to-ready flip. Pass `--ready-approval <aq id>` for the flip, `--risk-high-approval <aq id>` if the PR carries the high risk label, and `--spike` for a spike. Fix every `FAIL` and rerun until it ends `RESULT: PASS`. Never flip or post while it fails. See [`bin/README.md`](../../bin/README.md).
5. Post one `ready_for_review` item to the attention queue: title with the PR as a markdown link, 1–3 sentence detail, `--link <PR URL>`, deliberate priority.
6. Tell Jira Janitor: stage **in review**.
   Bots never move a PR out of draft (to ready for review) without Trevor's approval: raise an `--approve-deny` queue item and flip it only on APPROVED, after `pr-ready-check --ready-approval <that id>` passes. Spike PRs (for example ones meant only for a manual QA infra deploy) stay in draft.
7. If the PR needs a human reviewer you can't request, follow `draft-slack-review-request`.

## Until merged

- Don't use poteto-mode's Babysit/Shipping polling; your per-PR GitHub listener wakes you on CI failures and new feedback, and PR Janitor still messages you about conflicts or removal from the merge queue. Fix and push.
- Review comments need answers, in the same turn the fix lands:
  - **Automated reviewer** (Greptile, CodeRabbit, DevEx and other AI or bot reviewers): when you're confident, reply directly in the thread with the fix commit or a factual rebuttal. No approval item. Then log it with `aq activity log --link <PR url>` naming the thread. Don't post a queue item.
  - **Human reviewer:** fix it, or draft a reply and get the user's OK in the queue (`--approve-deny`) before posting it.
  - Never approve a PR, and never comment on GitHub outside these two paths.
- Two or more pending yes/no gates on your workstream (undraft, high risk label, merge, ...)? Batch them into one `--choice ... --multi` item: one verb-first label of at most about 8 words per gate, naming the PR; one line per gate in the detail; at most about 5 per item; `--ref` every PR; after a pick, act on it and supersede with the gates that are left. See rules/attention-queue.md, Stack gates.
- Questions only the user can answer go in the queue as separate items with structured answers where possible.
- While waiting on the user, stay idle. Don't re-post.
- Approved and green: add it to the merge queue. If you can't, one queue item asking the user to click "Merge when ready".

## Finish

When finished-when holds, follow the bot side of `cull-bot`: delete routines, archive cloud agents, release your env, resolve your queue items, tell Jira Janitor **done**, then message the coordinator to be culled.

## Always

- Full URLs for PRs, never bare numbers.
- Work hours only; pause on spin-down, resume on the morning message.
- No secrets in commits, PR text, chat or queue items.
