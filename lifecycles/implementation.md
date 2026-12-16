# Implementation lifecycle

```mermaid
sequenceDiagram
  participant EA
  participant B as Implementation bot
  participant OJ as Ona Janitor
  participant JJ as Jira Janitor
  participant AR as Adversarial-review agent
  participant PJ as PR Janitor
  participant AQ as Attention queue
  participant T as Trevor
  EA->>B: Brief (finished when: PR merged)
  B->>B: Assess state (PR, CI, threads, conflicts)
  opt full stack needed
    B->>OJ: Request env
    OJ-->>B: env id
  end
  B->>JJ: Stage: in progress
  JJ-->>B: Ticket key for PR title
  B->>B: Build, push, iterate until CI green
  B->>AR: Try to break it
  AR-->>B: Findings
  B->>B: Address findings, add risk label
  B->>AQ: ready_for_review (+ draft Slack review request)
  B->>JJ: Stage: in review
  B->>B: Rename to "<PR#> <descriptor>"
  loop until approved
    B->>B: PR listener wakes it: CI red / feedback
    PJ->>B: Conflict / pulled from merge queue
    T->>AQ: Reply / approve draft reply
    AQ-->>B: Reply
    B->>B: Fix, push
  end
  B->>B: Add to merge queue (or ask Trevor to click Merge when ready)
  B->>JJ: Stage: done
  B->>OJ: Release env
  B->>EA: Finished, please cull
```

## Details that come up a lot

- **Merge, don't rebase** when another PR is stacked on yours.
- **Pulled from the merge queue**: PR Janitor tells you (the listener doesn't report it); fix (merge main, regenerate generated files, get CI green) and re-queue.
- **Flaky checks**: rerun genuine infra flakes and say so; don't paper over real failures.
- **Review-bot findings** (AI code-review bots, etc.) need an answer: fix them, or draft a reply for Trevor to approve in the queue before posting.
- **Draft PRs**: Bots never move a PR out of draft (to ready for review) without Trevor's approval: raise an `--approve-deny` queue item and flip it only on APPROVED. Spike PRs (for example ones meant only for a manual QA infra deploy) stay in draft.
- **Questions only Trevor can answer** (for example "do the required secrets exist in every target environment?") go in the queue as separate, clear items, ideally with `--approve-deny` or `--choice`.
