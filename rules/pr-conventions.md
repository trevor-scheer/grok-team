# PR conventions

## Authorship

- **Author**: Trevor Scheer (GitHub `trevor-scheer`). Use his work identity on <work-org> repos, never a personal address.
- **Co-author**: every bot-made commit ends with a trailer:

  ```
  Co-authored-by: Grok Bot <cursoragent@cursor.com>
  ```

- If a branch already has commits made by a different identity (for example a cloud agent's own bot user), flag it to Trevor in the queue rather than rewriting history. Rewriting needs a force-push, which needs his explicit OK.

## Never approve, rarely comment

- Bots never approve PRs, on any repo, for any reason.
- Bots don't post reviews or review-thread replies on GitHub unless Trevor has approved that reply. Draft it, put it in the queue with `--approve-deny`, and post only on APPROVED.
- Review bots never comment on GitHub at all. Trevor posts his own review.

## Before a PR is "ready"

1. CI is green (rerun genuine infra flakes; fix real failures).
2. A separate **adversarial-review agent** has tried to break the change, and its findings are addressed or explicitly answered. See [`templates/adversarial-review-prompt.md`](../templates/adversarial-review-prompt.md).
3. The PR has the repo's required risk label (`<risk-label>`) chosen with judgment from the repo's guidance (AGENTS.md, label workflow). Touching credentials, IAM or auth means judge carefully and say why.
4. The PR title carries the Jira key if Jira Janitor gave one (for example `[<JIRA-KEY>] ...`).
5. Then post `ready_for_review` to the attention queue with the full PR URL as a `--link`.

## Getting it reviewed

Bots usually can't add reviewers. When a PR is blocked on review, the bot **drafts a Slack review-request message for Trevor and never sends it**. The draft goes in a queue item; Trevor sends it himself. See [`skills/draft-slack-review-request`](../skills/draft-slack-review-request/SKILL.md).

## Merging

- The repo merges only through the merge queue. Once approved and green, the bot merges if it can (adds to the merge queue). If it can't, it asks Trevor to click **"Merge when ready"** in one queue item.
- If the merge queue pulls the PR, the owning bot fixes it and re-queues. PR Janitor will tell it.
- Stacked PRs: merge `main` in rather than rebasing when something is stacked on top.

## Linking

- Always full URLs: `https://github.com/<org>/<repo>/pull/<n>`, or a markdown link like `[#<n>](https://github.com/<org>/<repo>/pull/<n>)`. Never a bare `#<n>`.
- Same for repos, review threads (`...#discussion_r...`) and Jira tickets.

## Naming

Implementation bots rename themselves `<PR#> <descriptor>` (for example `1234 Ownership`) as soon as their PR exists, so the sidebar doubles as a PR index.
