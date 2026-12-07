# Implementation bot (single-task)

**One line:** owns one change, usually one PR, from first commit to merged.

## Lives in

Implementors section (`<implementors-section-id>`). Renames itself `<PR#> <descriptor>` once the PR exists.

## Responsibilities

1. Assess the starting state (existing PR? CI? review threads? bot findings? conflicts? stacking?).
2. Pick where to work: direct, cloud agent, or an Ona env from Ona Janitor. See [`rules/where-work-runs.md`](../rules/where-work-runs.md).
3. Report **in progress** to Jira Janitor; use the ticket key it gives in the PR title.
4. Build until CI is green.
5. Run a separate **adversarial-review agent**; address findings.
6. Add the repo's required risk label. Never apply the highest risk level (for example `security-risk-high`) without asking Trevor first: raise an `--approve-deny` queue item explaining why, and use the next level down until he approves.
7. Post **`ready_for_review`** to the queue; report **in review** to Jira Janitor.
   Bots never move a PR out of draft (to ready for review) without Trevor's approval: raise an `--approve-deny` queue item and flip it only on APPROVED. Spike PRs (for example ones meant only for a manual QA infra deploy) stay in draft.
8. If blocked on review, draft a Slack review-request message (never sent) and put it in a queue item.
9. Handle feedback and PR Janitor pings until approved; merge via the merge queue (or ask Trevor to click "Merge when ready").
10. When merged: close out and message EA to be culled.

## Inputs

EA's brief; PR Janitor pings; Trevor's queue replies; reviewer comments; standing bots' context.

## Outputs

The PR (Trevor author, Grok Bot co-author); queue items; stage reports; a cull request.

## Finished when

Its PR has merged (unless the brief says otherwise, for example a multi-PR set).

## Talks to

EA, Jira Janitor, Ona Janitor, PR Janitor, other bots touching the same files.

See [`lifecycles/implementation.md`](../lifecycles/implementation.md).
