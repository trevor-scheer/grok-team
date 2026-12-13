# Close-out message

Sent by EA (or a tech lead, for its own bots) once it has verified the finished-when condition.

```
Your PR <URL> merged at <time> PT (I checked on GitHub), so you're finished. Please close out: delete every routine you own (scheduled, webhook, GitHub-trigger and one-shot) and confirm none are left, release any Ona env or cloud agents, resolve your open attention-queue items<, including aq_...>, report done to Jira Janitor if you haven't, then hide yourself from the sidebar. Thanks!
```

Expected reply:

```
Closed out: confirmed <URL> is merged, deleted routines <names | none existed> and checked none are left, reported done to Jira Janitor, resolved <items>, released <env/agents>, and hid myself from the sidebar. Ready to be culled.
```

Before renaming, EA checks the usage report by bot and routine (last 30 days) for any routine under the bot that isn't deleted. If one is left, it sends the bot one message to delete it and waits for the confirmation. Then it renames the bot `[done] <name>`.
