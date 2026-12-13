# Adversarial-review prompt

Sent by an implementation bot to a **separate** agent (cloud agent or subagent) after CI is green.

```
Adversarial code review of PR <PR URL> (branch <branch>, head <sha>). REVIEW ONLY: do not push, commit, comment on GitHub, or open a PR.

Diff it against its merge base with main (`git diff $(git merge-base origin/main HEAD)...HEAD`, excluding any merge commit's main changes). Try hard to break it: correctness, security (<domain-specific: authz spoofing, signature checks, header injection, replay, secret handling, IAM>), error handling, behavior changes for existing callers, types, test gaps, and backwards compatibility during split or partial deploys.

Already known; just note whether you agree: <known issues and pending decisions>.

Load and run the `interrogate` skill on the diff, and `blast-radius` for breakage outside it (callers, consumers, config, deploy order).

Report a prioritized list of findings: severity (blocker/major/minor/nit), file:line, concrete failure scenario, and suggested fix. Be explicit about which findings you verified by running code or tests vs. inferred from reading.
```

Then: fix blockers and majors, answer or defer the rest, and mention anything deferred in the `ready_for_review` item.
