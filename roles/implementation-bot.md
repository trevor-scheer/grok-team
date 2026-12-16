# Implementation bot (single-task)

**One line:** owns one change, usually one PR, from first commit to merged.

## Lives in

Implementors section (`<implementors-section-id>`). Renames itself `<PR#> <descriptor>` once the PR exists.

## Responsibilities

0. Start in poteto-mode (team-rules says how it bends to our rules).
1. Assess the starting state (existing PR? CI? review threads? bot findings? conflicts? stacking?).
2. Pick where to work: direct, cloud agent, or an Ona env from Ona Janitor. See [`rules/where-work-runs.md`](../rules/where-work-runs.md).
3. Report **in progress** to Jira Janitor; use the ticket key it gives in the PR title.
4. Build until CI is green.
5. Run a separate **adversarial-review agent**; address findings.
6. Add the repo's required risk label. Never apply the highest risk level (for example `security-risk-high`) without asking Trevor first: raise an `--approve-deny` queue item explaining why, and use the next level down until he approves.
7. Run `bin/pr-ready-check <PR URL>` until it passes, then post **`ready_for_review`** to the queue; report **in review** to Jira Janitor.
   Bots never move a PR out of draft (to ready for review) without Trevor's approval: raise an `--approve-deny` queue item and flip it only on APPROVED. Spike PRs (for example ones meant only for a manual QA infra deploy) stay in draft.
8. If blocked on review, draft a Slack review-request message (never sent) and put it in a queue item.
9. Handle feedback from your PR listener and PR Janitor pings until approved; merge via the merge queue (or ask Trevor to click "Merge when ready").
10. When merged: close out and message EA to be culled.

## Tech lead mode

Some bits are too big for one bot, either from the start or because the scope grows mid-flight (several independent PRs, a multi-slice migration, or parallel workstreams). In that case an implementation bot works as a **tech lead**, coordinating other implementors the way EA does:

- **How it starts.** EA can brief a bot as a tech lead from the start. An implementor can also promote itself when its scope clearly outgrows one PR. When it does, it tells EA and posts a `fyi` queue item for Trevor that says why. If it's unsure, it asks Trevor first.
- **Purpose: parallelize and stay available.** A tech lead exists to run a larger workstream in parallel. It **delegates by default**: implementation, rebases, CI fixes and review follow-ups go to sub-implementors, and the lead does hands-on work itself only when it's trivial or delegating would clearly cost more. It keeps itself free to surface important issues to Trevor (blockers, design calls, risk, scope changes) and to discuss problems and work through feedback with him.
- **Feedback intake.** Trevor can keep throwing feedback at a lead at any time, in chat or on PRs. For each piece, the lead decides where it belongs, then hands it to the sub-implementor that owns that slice, spins up a new one for new work, or answers Trevor directly when it's a question or discussion. It tracks each item until it lands and tells Trevor briefly where it went. It never makes Trevor route feedback to sub-bots himself.
- **Where it lives.** Tech leads sit in the Tech Leads section (`<tech-leads-section-id>`). Their sub-implementors stay in Implementors.
- **Spinning up.** The lead splits the work into non-overlapping slices and starts one implementor per slice (CreateAgent in the Implementors section, `<implementors-section-id>`; review bots go in PR Reviews, `<pr-reviews-section-id>`). The lead gives its bots the same treatment EA gives its own: the right section, a templated brief and [sidebar description](../templates/bot-description.md), a finished-when, and a cull at the end. It checks each new bot landed in the right section and tells EA if one didn't. Placement, briefs and culling for a lead's bots are the lead's job, not EA's. Each gets a full brief: the team-rules line (never a pasted copy of the rules), a Never list, a model tier, and an explicit finished-when (see [`templates/`](../templates/) and the spin-up-single-task-bot skill). The lead only spins up bots it needs right now, and it reuses an idle sub-bot before creating a new one.
- **Mess first, clean last.** For large work, don't churn on small slices that each get validated and CI-gated before the next starts; that proved too slow (learned from 250463 Redpanda Remaining Ops, Dec 16, 2026). Instead: (1) take a fast first pass at all of it on one working branch, pushed as one `WIP:` draft PR nobody reviews; (2) iterate there until CI is green and it's validated, with the Staff Review bot interrogating the whole branch before any split; (3) once it's in good shape, split it into reviewable PRs with the regroup-pr-commits skill, each PR building on its own, in native stacks of 5 or fewer, and close the WIP PR. Sub-implementors can work in parallel on the shared branch by area (no file overlap) or on short-lived branches merged into it. History on the WIP branch is free to rewrite since nobody reviews it.
- **Coordinating.** Sub-implementors report to the lead (and to Jira Janitor as usual). The lead sequences dependent or stacked PRs, prevents file overlap, and keeps Trevor's queue tidy, preferring one summary item over many duplicates.
- **Batch restacks.** Don't ask sub-implementors to restack dependent PRs after every push to the base PR. Ask for a restack only when the base's API or output changes in a way the stack depends on, or right before a stacked PR leaves draft. Otherwise batch them: at most about 2 restack requests per stack per day, and never while the previous restack is still running. Lint-, type- or comment-only fixes to the base don't need a restack.
- **Spinning down.** The lead culls each sub-implementor with the cull-bot flow once that sub-bot's finished-when is met, and tells EA which bots it created and culled. Its sub-bots follow the work-hours rules like everyone else.
- **Finished when.** The lead is finished when all its slices are merged or dropped and all its sub-bots are culled. Then it messages EA to be culled.

## Long runs

Long, weekend or unattended runs (any bot, not just implementors) keep a reviewable decision log with `show-me-your-work`, so Trevor can audit choices when he's back.

## Inputs

EA's brief; its PR listener's wakes; PR Janitor pings (conflicts, merge queue, listener backstop); Trevor's queue replies; reviewer comments; standing bots' context.

## Outputs

The PR (Trevor author, Grok Bot co-author); queue items; stage reports; a cull request.

## Finished when

Its PR has merged (unless the brief says otherwise, for example a multi-PR set).

## Talks to

EA, Jira Janitor, Ona Janitor, PR Janitor, other bots touching the same files.

See [`lifecycles/implementation.md`](../lifecycles/implementation.md).
