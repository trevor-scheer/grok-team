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
  B->>B: Delete every routine it owns, confirm none are left
  B->>B: Archive cloud agents
  B->>OJ: Release Ona env (if any)
  B->>B: Resolve all own queue items (aq resolve --mine)
  B->>JJ: Stage: done (if not already)
  B->>B: Hide self from sidebar
  B-->>EA: Closed out, ready to be culled
  EA->>EA: Usage report by bot and routine: no routine left under the bot
  EA->>B: Rename to "[done] <name>"
```

The close-out message EA sends is in [`templates/close-out-message.md`](../templates/close-out-message.md).

## Routine check

The bot deletes every routine it owns (scheduled, webhook, GitHub-trigger and one-shot), then lists its routines and confirms none are left. Before renaming, EA (or the bot's tech lead) checks the usage report broken down by bot and routine for the last 30 days. If any routine under the bot isn't deleted, it sends the bot one message to delete it and waits for the confirmation. Dead routines on culled bots keep firing or sit paused forever, so don't skip this check.
