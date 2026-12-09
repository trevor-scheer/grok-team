# Spin-down message (EOD)

## To every working bot

```
From EA: Trevor called EOD <| it's 6 PM PT>. Start no new work. If you have work in progress right now (a fix, CI run, review round or investigation already under way), finish it first, then spin down. If you're idle or blocked on Trevor or a review, spin down now. Spinning down means: push anything mid-flight, stop your cloud agents, pause your own watch/babysit routines, and tell EA in one line where you stopped. Tell Ona Janitor whether your env is still in use (it'll be stopped, not deleted) or can be released. PRs already in the merge queue can stay there. Don't resume until EA sends the morning resume (8:30 AM PT next workday).
```

## To Ona Janitor

```
From EA: EOD. Stop growing the warm pool and stop envs bots release tonight. Some bots may still be finishing in-flight work; keep their envs available until each tells you it's done, then stop (don't delete) envs still in use so they can restart in the morning. Pause your own routines once the last one is done. Resume when I send the morning message.
```

## To other janitors (Jira, PR, Queue, Efficiency)

```
From EA: EOD. Pause your routines so nothing runs overnight. Resume when I send the morning message.
Queue Janitor: keep the queue server and watchdog serving.
Efficiency Janitor: if today's meta review (efficiency + retro) hasn't run yet, run it now, then pause.
```
