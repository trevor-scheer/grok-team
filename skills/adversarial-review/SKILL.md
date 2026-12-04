---
name: adversarial-review
description: >-
  Use when your PR's CI is green and before you post it ready_for_review:
  have a separate agent try hard to break the change, then fix or answer
  what it finds.
---
# Adversarial review

A second pair of eyes that is trying to break the change, not approve it. Run it every time before `ready_for_review`.

## Run it

Start a **separate** agent (cloud agent or subagent), not yourself. Send it:

```
Adversarial code review of PR <PR URL> (branch <branch>, head <sha>). REVIEW ONLY: do not push, commit, comment on GitHub, or open a PR.

Diff against the merge base with main (`git diff $(git merge-base origin/main HEAD)...HEAD`). Try hard to break it: correctness, security (<the risks specific to this change>), error handling, behavior changes for existing callers, types, test gaps, and backwards compatibility during partial deploys.

Already known; just say whether you agree: <known issues, pending decisions>.

Report a prioritized list: severity (blocker/major/minor/nit), file:line, concrete failure scenario, suggested fix. Say which findings you verified by running code or tests vs. inferred from reading.
```

Tailor the security line to the change: secret handling and IAM for infra, authz and signatures for auth or API-edge work, ownership correctness for CODEOWNERS changes.

## Act on it

- Fix blockers and majors, push, and wait for CI again.
- Minor and nit: fix if cheap; otherwise note them.
- If you disagree with a finding, write down why.
- Mention anything deferred in the `ready_for_review` item's detail so the user isn't surprised.

Don't post the review on GitHub. It's for you.
