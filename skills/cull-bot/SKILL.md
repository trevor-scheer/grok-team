---
name: cull-bot
description: >-
  Use when a single-task bot's finished-when condition is met: the bot closes
  out its own loose ends, including deleting every routine it owns, and the
  coordinator verifies no routines are left, then renames it "[done] ..." once
  it has hidden itself. Never cull early.
---
# Cull a bot

## Coordinator side

1. **Trigger**: the bot says it's finished; PR Janitor reports its PR merged or closed; or (review bots) the user approved, the PR merged/closed, or ~3 days quiet.
2. **Verify** the finished-when yourself (GitHub, Jira). If it doesn't hold, tell the bot what's left and stop. Never cull early.
3. Send the close-out message once, marked urgent ([template](../../templates/close-out-message.md)):

   ```
   Your PR <URL> merged at <time> (I checked on GitHub), so you're finished. Please close out: delete every routine you own (scheduled, webhook, GitHub-trigger and one-shot) and confirm none are left, release any Ona env or cloud agents, resolve your open attention-queue items, report done to Jira Janitor if you haven't, then hide yourself from the sidebar. Thanks!
   ```

4. When it confirms, check that no routines are left: run the usage report broken down by bot and routine for the last 30 days, narrowed to this bot. If any routine under it isn't deleted, send the bot one message naming it and wait for the confirmation.
5. Rename it `[done] <name>`, tell PR Janitor, and update your task tracking.

## Bot side

When told you're finished (or when you see your finished-when hold):

1. Delete every routine you own (scheduled, webhook, GitHub-trigger and one-shot, paused or not), then list your routines and confirm none are left.
2. Archive any cloud agents you started.
3. Release your Ona env to Ona Janitor.
4. `aq resolve --mine --note "<why>"`; check `aq list --mine` is empty.
5. Tell Jira Janitor **done** (if you reported stages).
6. Hide yourself from the sidebar.
7. Reply once to the coordinator: what you confirmed and cleaned up, which routines you deleted and that none are left, and "ready to be culled".

If something is genuinely still open (a follow-up the user asked for), say so instead of closing out, and let the coordinator decide.
