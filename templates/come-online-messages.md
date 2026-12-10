# Come-online messages (8:30 AM PT)

## Ona Janitor (sent first)

```
Good morning, it's 8:30 AM PT and time to come online<; note any part-day OOO>. You go first: restart every Ona env a bot was actively using at spin-down, confirm each one is running and reachable, top up the warm pool, and resume your routines. Then reply to me with which envs are up for which bots, plus any that failed or were released overnight and need a fresh env. I'll hold the Ona-dependent bots until you confirm.
```

## Jira Janitor

```
Good morning, it's 8:30 AM PT and time to come online. Resume your routines and your normal sweeps. Implementation bots will start reporting stage changes to you shortly.
```

## PR Janitor

```
Good morning, it's 8:30 AM PT and time to come online. Resume your routines and your normal PR sweeps. If any tracked PR merged or closed overnight, tell me so I can retire its bot.
```

## Efficiency Janitor

```
Good morning, it's 8:30 AM PT and time to come online. Resume your routines and your daily meta reviews (efficiency + retro). Proposals go to Trevor's queue as usual.
```

## Queue Janitor

```
Good morning, it's 8:30 AM PT and time to come online. Resume your routines and your hourly queue sweeps, confirm the attention queue is up and serving, and reply to me with a yes or no plus any problems.
```

## Implementation bot (one per bot, after Ona Janitor replies)

Skip held bots: they get no message and no env restart. A held bot is one blocked on Trevor or held on another PR, with no paused routine or cloud agent to resume. Trevor's queue answer or a PR Janitor notice wakes them when something changes.

```
Good morning, it's 8:30 AM PT and time to come online. <Ona Janitor is holding your env <name> (<id>); ask it to hand it back. | You have no Ona env right now; ask Ona Janitor for a fresh one if you need it.> Act on any PR Janitor notices and queue replies that came in overnight (don't poll GitHub), resume your paused routines and cloud agents, report a stage change to Jira Janitor if there is one, and continue. <Overnight changes that affect you, e.g. "<PR URL> merged, so your hold should lift; merge main in.">. If you're still blocked on Trevor, stay idle and don't re-post your queue item. If your PR merged or closed, message me to be culled.
```

## Review bot

```
Good morning. Re-check <PR URL>. If Trevor approved it, it merged or closed, or there's been no activity for about 3 days, tell me and I'll retire you. Otherwise review only what changed since your last pass and update your queue item.
```

## Standing bots

```
Good morning, it's 8:30 AM PT and time to come online. Resume your normal work and routines.
```
