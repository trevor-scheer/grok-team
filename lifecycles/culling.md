# Finishing and culling

A bot is culled only when its **finished-when** is met and verified. EA never culls early.

## Triggers

- The bot messages EA: "finished, please cull".
- PR Janitor reports the bot's PR merged or closed.
- Review bots: Trevor approved, PR merged/closed, or ~3 days with no activity.
- At come-online: a bot whose PR merged or closed overnight.

## Steps

```mermaid
sequenceDiagram
  participant EA
  participant B as Finished bot
  participant JJ as Jira Janitor
  participant OJ as Ona Janitor
  EA->>EA: Verify on GitHub / Jira that finished-when holds
  EA->>B: You're finished, please close out
  B->>B: Delete own routines and listeners
  B->>B: Archive cloud agents
  B->>OJ: Release Ona env (if any)
  B->>B: Resolve all own queue items (aq resolve --mine)
  B->>JJ: Stage: done (if not already)
  B->>B: Hide self from sidebar
  B-->>EA: Closed out, ready to be culled
  EA->>B: Rename to "[done] <name>"
```

The close-out message EA sends is in [`templates/close-out-message.md`](../templates/close-out-message.md).
