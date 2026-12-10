# EA: come online (8:30 AM PT, workdays)

**Trigger:** cron, 8:30 AM Pacific, Monday to Friday.

**Prompt (paraphrased from how EA runs it):**

> It's 8:30 AM PT. Check Trevor's calendar for today. If he is OOO for the whole workday, do nothing and stop. A part-day OOO doesn't skip the day; mention it in every resume message.
>
> 1. Message Ona Janitor first: restart the envs of bots that have work today (not held bots), confirm each is running and reachable, top up the warm pool, resume routines, and reply with which envs are up for which bots and which bots need a fresh one. Hold Ona-dependent bots until it replies.
> 2. Message Jira Janitor, PR Janitor, Efficiency Janitor and Queue Janitor to resume their routines. Ask PR Janitor to report overnight merges/closes. Ask Queue Janitor to confirm the attention queue is up (yes/no plus problems).
> 3. Message each implementation bot that has work today individually with its env status, what changed overnight that affects it, and the standard resume instructions (act on overnight PR Janitor notices and queue replies, no GitHub polling; resume routines and cloud agents; report stage changes to Jira Janitor; stay idle without re-posting if blocked on Trevor; ask to be culled if the PR merged or closed). Skip held bots entirely: A held bot is one blocked on Trevor or held on another PR, with no paused routine or cloud agent to resume.
> 4. Message each review bot to re-check its PR; cull it if Trevor approved, it merged/closed, or ~3 days quiet.
> 5. Message standing bots to resume.
> 6. Close out any bot whose PR merged or closed overnight (verify on GitHub first).
> 7. Send Trevor a morning summary: what came back, failures, what's waiting on him.

See [`templates/come-online-messages.md`](../templates/come-online-messages.md) for the exact messages.
