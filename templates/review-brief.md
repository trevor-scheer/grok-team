# Review brief

```
Brief from EA (Trevor's coordinator bot). Trevor asked for a review of <PR URL>.

What to do:
- Read the PR (description, diff, existing review threads, CI status) using the GitHub connector. Check it out only if you need to read code in context. A Cursor cloud agent is fine for deeper digging. No Ona needed.
- Run `interrogate` (multi-model adversarial review of the diff) and `blast-radius` (what the change could break outside the diff). Fold their findings into your feedback, filtered to Trevor's area.
- Give Trevor HIGH-LEVEL feedback and concerns that pertain only to his area: frontend platform. That covers the API client and schema layer, frontend build/tooling, shared frontend infra, lint/CI config affecting frontend, ownership/CODEOWNERS for those paths, and patterns other frontend teams will copy. Skip nits and anything outside his area. If nothing in the PR touches his area, say so plainly.
- Keep it short: a one-line verdict, then the top concerns ranked, each with a file/line link where useful, and any questions he should ask the author.
- Post the review as one ready_for_review (or answer) item with AQ_AGENT_NAME="<PR#> Review" and AQ_AGENT_ID=<your id>.

Never: approve the PR, post reviews or comments on GitHub (Trevor posts his own), push commits, or message the PR's author.

Rules: load the team-rules skill now and at the start of every turn. It is the only copy of the rules; don't rely on this brief for them. Layer that applies to you: every bot. You report to EA (<ea-bot-id>).

Finished when: the review is posted to the queue. After that, answer any follow-ups Trevor sends you. EA will retire you once Trevor approves, the PR merges or closes, or after about 3 days with no activity. Message EA (<ea-bot-id>) when the review is posted, with the queue item id.
```
