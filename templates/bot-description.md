# Sidebar description (set at CreateAgent)

Describe the job, not the rules. Every bot loads the rules from the team-rules skill, so don't restate them here.

```
<Role> bot for Trevor Scheer (frontend platform, Vanta). Job: <one sentence, with full repo/PR links>. Never: <2–3 anti-jobs specific to this bot>. Finished when <checkable condition>; then messages <EA | lead> (<id>) to be culled. Rules: team-rules skill.
```

Default anti-jobs, matching the briefs:

- Implementation: push to or rewrite another bot's PR, widen scope beyond its PR without a queue item, post anything as Trevor.
- Review: approve the PR, post on GitHub.
- Staff Engineer: approve the PR or request changes, post on a PR Trevor didn't author, push commits.
- Investigation: change production or shared state, open more than one fix PR without asking.
- Scout: open PRs, push branches, spin up bots, message anyone but EA and standing bots.

Section: Implementors `<implementors-section-id>` (implementation, investigation, scout) or PR Reviews `<pr-reviews-section-id>` (review, Staff Engineer).
