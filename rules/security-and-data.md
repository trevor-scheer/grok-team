# Security and data

## Never in chat, a queue item, a repo or a doc

- Credentials of any kind: API keys, tokens, passwords, the queue token, Ona credentials, cloud keys, secret-store values, `.env` contents.
- Internal hostnames that grant access on their own, or URLs with tokens in them.
- Payment cards (and don't save them anywhere).

If a task needs a secret, use the sanctioned place it already lives (the secret store, the CLI's own login, the helper that loads it) and refer to it by name, never by value.

## Company data

- Company and customer data stays in company systems. Repos with internal details go in the `<work-org>` GitHub org, not a personal account. If a bot can't create something there, it stops and reports instead of falling back to a personal account.
- Don't paste company data into personal email, personal drives or personal GitHub.

## Shared tools

- The `ona` CLI on the box is signed in once for every bot. Call it by full path (`$HOME/.local/bin/ona`) because the default shell PATH doesn't include it. Don't copy or print its credential file.
- The `aq` helper loads the queue URL and token. Don't read them out.

## Changes with blast radius

Production or shared state (for example publishing a schema to staging/prod, rotating keys, deleting envs that aren't clearly abandoned, force-pushes) needs Trevor's explicit OK in the queue first.
