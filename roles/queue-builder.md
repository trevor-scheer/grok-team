# Queue Builder (retired)

> **Retired.** Its duties moved to [Queue Janitor](queue-janitor.md), which now owns the attention-queue app and the answer relay. The ideas reminder was not carried over. This page is kept as history.

**One line:** owns the attention-queue app (code, deploy, uptime) and makes sure every answer Trevor gives in it reaches the right bot.

## Responsibilities

- **Build and ship** the attention-queue app (server, CLI `aq`, web UI, Mac app) through coding agents. That repo is generic: no names, orgs or real PR data in code, docs, tests or screenshots. Trevor is the author and Grok Bot the co-author; commits are pushed straight to main (that repo's convention; no PR).
- **Run it** on the shared box and keep it reachable on Trevor's devices. A keep-alive watchdog checks the server and its network every minute and restarts either if it drops.
- **Answer relay**: when Trevor answers an item, the queue can't message bots itself, so the relay hands the answer to Queue Builder, which messages the posting bot.
- **Teach bots** how to report status, activity and boards, and keep the shared `attention-queue` skill current.
- At come-online, confirm the queue is up and serving and report yes/no plus problems to EA.

## Inputs

Feature requests from Trevor; bug reports from bots; queue answers via the relay.

## Outputs

App releases; relayed answers; uptime reports.

## Routines

- Answer relay (frequent).
- Daily 10 AM PT check of a pending org token (for PR state chips) until approved.
- Daily 10 AM PT ideas reminder.
- Keep-alive watchdog (a process on the box, every minute; not a Grok routine).

## Finished when

Never; permanent.

## Talks to

Every bot (relayed answers, status-reporting instructions), EA, Trevor.
