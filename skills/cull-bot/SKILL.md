---
name: cull-bot
description: >-
  Use when a single-task bot's finished-when condition is met: the bot closes
  out its own loose ends, and the coordinator verifies, then renames it
  "[done] ..." once it has hidden itself. Never cull early.
---
# Cull a bot

## Coordinator side

1. **Trigger**: the bot says it's finished; PR Janitor reports its PR merged or closed; or (review bots) the user approved, the PR merged/closed, or ~3 days quiet.
2. **Verify** the finished-when yourself (GitHub, Jira). If it doesn't hold, tell the bot what's left and stop. Never cull early.
3. Send the close-out message:

   ```
   Your PR <URL> merged at <time> (I checked on GitHub), so you're finished. Please close out: delete your routines, release any Ona env or cloud agents, resolve your open attention-queue items, report done to Jira Janitor if you haven't, then hide yourself from the sidebar. Thanks!
   ```

4. When it confirms, rename it `[done] <name>`. Update your task tracking.

## Bot side

When told you're finished (or when you see your finished-when hold):

1. Delete your routines and listeners.
2. Archive any cloud agents you started.
3. Release your Ona env to Ona Janitor.
4. `aq resolve --mine --note "<why>"`; check `aq list --mine` is empty.
5. Tell Jira Janitor **done** (if you reported stages).
6. Hide yourself from the sidebar.
7. Reply to the coordinator: what you confirmed and cleaned up, "ready to be culled".

If something is genuinely still open (a follow-up the user asked for), say so instead of closing out, and let the coordinator decide.
