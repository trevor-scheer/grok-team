# Notes and open questions

Things this export could not confirm, or that someone should decide.

## Scrubbed on purpose

This repo lives on a personal account, so company-specific details were removed under the team rule "no company data to personal accounts". Placeholders stand in for them:

| Placeholder | Means |
|---|---|
| `<work-org>` | The employer's GitHub org |
| `<org>/<repo>` | A specific work repository |
| `<PR URL>`, `#<n>` | A specific pull request |
| `<JIRA-KEY>` | A Jira ticket key |
| `<risk-label>` | The risk/security label the work repo requires on every PR |
| `<team>` | Trevor's team |
| `<ea-bot-id>`, `<jira-janitor-id>`, `<ona-janitor-id>`, `<...-section-id>` | Grok Bot ids and sidebar section ids, kept in EA's notes |

Fill them in when you use a template. Don't add the real values back to this repo.

## Couldn't confirm

- **Exact cron strings** for the janitors' routines. Schedules here come from what each bot said in chat (for example "hourly, next run around :23 past"), not from reading the routine definitions.
- **Jira Janitor's PR watch**: described as "whenever you open or merge a PR in the main work repo". It may be a GitHub listener or a polling routine.
- **Queue Janitor's keep-alive watchdog** (inherited from Queue Builder) is a process on the box, not a Grok routine. An hourly routine to re-run its startup script after a box replacement was offered; not confirmed whether Trevor accepted it.
- **Investigation bots** have no separate sidebar section; they have been created in Implementors.
- Other standing bots beyond the Northstar and platform bots were not researched.

## Decisions for Trevor

- Whether the old v1 "Refresh Attention Queue Page" routine (paused when v2 shipped) should be deleted.
- Which of the proposed `skills/` to install. EA installs the approved ones.
- Whether to spin bots down at the start of a part-day OOO. Today the rule is: only whole-day OOO skips a day; part-day OOO doesn't stop bots.

## Authorship of this repo

Commits are authored and committed as `Trevor Scheer` with the email he uses on his personal GitHub repos (the same one as the initial commit of his personal attention-queue repo), plus a `Co-authored-by: Grok Bot <cursoragent@cursor.com>` trailer. History was squashed to one commit before anything was pushed, so no commit carries the earlier company-specific draft or his work email.
