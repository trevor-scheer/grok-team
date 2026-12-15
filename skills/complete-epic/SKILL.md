---
name: complete-epic
description: >-
  Use when a Jira epic you track moves to Done, or a Launch Announcer nudge in
  #launch-announcement-nudges tags the user on an epic: check the epic is
  really finished, gather what shipped, draft the user's launch announcement in
  the drafter's format, and put it in one attention-queue item for them to
  post. Never submit the drafter or post to Slack yourself.
---
# Complete an epic

Every epic that hits Done gets a launch announcement. The Launch Announcer bot
nudges the epic's owners in #launch-announcement-nudges (C0BLVDAFHK6) with a
link to the drafter (`https://feature-announcement-drafter.vercel.app/api/nudge-click?ticket=<KEY>`).
The user fills in the drafter and it posts the announcement for them. Your job
is to make that a paste-and-submit job.

## Human gates
- Never submit the drafter, the "Wrong person tagged" form, or anything in
  Slack. The announcement posts as the user; only they send it.
- Draft only. The draft lives in the queue item, not in a repo or doc.

## Steps
1. **Check the epic is finished.** Every child is Done or Won't Do, and
   Investment Mix (`customfield_10042`) is set. If a child is still open, don't
   draft: tell the user what's left (or fix it under your normal status rules).
2. **Find the nudge.** Read #launch-announcement-nudges for the Launch
   Announcer message naming the epic key. Note its permalink and drafter link.
   If there's no nudge yet, use the drafter link pattern above.
3. **Gather what shipped.**
   - The epic description, especially its "Done when" section.
   - Each child ticket's summary and description.
   - The merged PRs behind them (`gh pr view`): title, the gist of the body,
     and who approved them (for Kudos).
   - Whether the work is customer facing or internal. The drafter posts
     internal epics to #updates-eng-launch and customer-facing ones to
     #updates-product-launch, based on the epic's roadmap visibility.
4. **Draft the announcement** in the user's voice, matching posts in those
   channels. The drafter's fields, as they show up in posts:
   - **Title:** one line, outcome first.
   - **Customer problem:** 1 to 3 sentences on what hurt before (for
     internal work, the customer is engineers).
   - **Solution:** 2 to 5 sentences on what changed and what readers get.
     Plain words, concrete numbers where you have them, no PR-by-PR detail.
   - **Kudos (optional):** people to thank and for what. Suggest names from
     PR reviewers and collaborators; the user picks.
   - "Submitted by" and the ticket link are added by the drafter.
   Run the prose through `technical-writing` and `unslop`.
5. **Post one queue item per epic** (attention-queue skill):
   `--kind ready_for_review --priority medium`, title like
   "Announce <epic name>: draft ready", the full draft in the body, and
   `--link` for the epic (`https://vanta.atlassian.net/browse/<KEY>`), the
   drafter link, the nudge permalink and each PR. Use `--key complete-epic-<KEY>`
   so a rerun doesn't duplicate it.
6. **Resolve the item** once the user has announced it (the post shows up in
   the launch channel) or says to skip it (`--declined`). Fold any edits they
   ask for into the draft with `aq update`, not a second item.
