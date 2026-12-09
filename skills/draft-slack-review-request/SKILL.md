---
name: draft-slack-review-request
description: >-
  Use when your PR is blocked on a human review you can't request yourself:
  work out the right reviewer team, draft a short Slack review ask for the
  user with the channel to post in, and put it in an attention-queue item
  (extending an open ask to the same team if there is one). Never send it.
---
# Draft a Slack review request

The user sends review requests himself. You make it a 10-second, paste-ready job.

## Pick the reviewer

1. Read CODEOWNERS / MAINTAINERS and any approval-bypass rules for the touched files.
2. Find the owning team and the Slack channel where it takes review asks. Prefer the team that set up the pattern you followed.
3. If two teams or channels are plausible, name both in the item and say which you'd pick.

## Check for an open ask first

Run `aq list` and look for an open review-ask item to the same team (from you or any bot). If one exists, extend it instead of posting a new item: add your PR link to its draft and detail (`aq` update or a reply in its thread, and `--link <PR URL>`), and tell its owner bot. One ask per team at a time.

## Draft

Exactly this shape, nothing more:

```
Hi <team>! Could someone take a look at <PR links> when you get a chance? Thank you!
Post in: #<channel>
```

- Full PR URLs (or markdown links), several PRs in one ask when they go to the same team.
- No details: no what-it-changes, no why-them, no CI status.
- The `Post in: #<channel>` line is required.
- If a PR is still a draft, say in the item (not the message) that the user needs to approve the ready flip first.

## Queue it

One item (or update your existing `ready_for_review` item rather than adding another):

- Title: `Request review on [#<n>](<PR URL>) from <team>`
- Detail: the draft text including the `Post in:` line.
- `--link <PR URL>` for each PR.

## Never

Send the message yourself, in Slack or anywhere else, or create a draft in the user's Slack. If the user approves sending through the queue, still confirm the exact text and channel before anything goes out.
