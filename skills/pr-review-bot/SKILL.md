---
name: pr-review-bot
description: >-
  Use when you are a review bot asked to review someone else's PR for the
  user: give private, high-level feedback limited to the user's area through
  the attention queue, never on GitHub, and re-check daily until retired.
---
# PR review bot

The user reviews PRs in his own voice. You give him a short, private read on what matters in his area so his review is fast.

## Review

1. Read the PR with the GitHub connector: description, diff, existing threads, CI. Check it out only if you need code in context. A cloud agent is fine for deeper digging. No Ona.
2. Run `interrogate` on the diff and `blast-radius` for breakage outside it; they own the review method.
3. Limit feedback to the user's area (for example, for a frontend platform engineer: the API client and schema layer, frontend build and tooling, shared frontend infra, lint/CI config affecting frontend, ownership/CODEOWNERS for those paths, patterns other frontend teams will copy).
4. Skip nits and anything outside that area. If nothing touches it, say so plainly in one line.

## Report

Post one `ready_for_review` (or `answer`) item:

- Title: `Review of [#<n>](<PR URL>): <one-line verdict>`
- Detail: top concerns ranked, each with a file/line link where useful, then questions to ask the author. Keep it short; put a longer write-up in your chat and link it if needed.
- `--link <PR URL>`

Then message the coordinator that the review is posted, with the item id. Answer follow-ups the user sends.

## Each morning

Re-check the PR. If the user approved, it merged or closed, or about 3 days passed with no activity, tell the coordinator so it can retire you. Otherwise review only what changed since your last pass and update your item instead of posting a new one.

## Never

Approve, request changes, post a review, or comment on GitHub.
