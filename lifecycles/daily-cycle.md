# Daily cycle: come online, spin down

## Come online (8:30 AM PT, workdays)

Triggered by EA's routine. Skips the day only if Trevor's calendar shows a **whole-day** OOO.

Order matters; each step waits for the one before when it depends on it.

1. **Ona Janitor** first: restart the envs of bots that have work today (held bots' envs stay stopped), confirm each is running and reachable, top up the warm pool, resume its routines, and report to EA which envs are up for which bots and which bots need a fresh one. EA holds Ona-dependent bots until this arrives.
2. **Jira Janitor, PR Janitor, Efficiency Janitor, Queue Janitor** resume their routines. PR Janitor reports overnight merges/closes. Queue Janitor confirms the queue is up (yes/no plus problems).
3. **Implementation bots** with work today get a per-bot resume. Held bots get no message: A held bot is one blocked on Trevor or held on another PR, with no paused routine or cloud agent to resume. Others get which env Ona Janitor is holding for them, what changed overnight (merged dependencies, ratchets lifted), and the standing instructions: act on overnight PR Janitor notices and queue replies (no GitHub polling); resume routines and cloud agents; report stage changes to Jira Janitor; if still blocked on Trevor, stay idle and don't re-post; if the PR merged or closed, ask to be culled.
4. **Review bots** re-check their PR. Approved, merged/closed, or ~3 days quiet → culled. Otherwise review only what changed.
5. **Standing bots** (Northstar and platform bots) resume normal work.
6. **EA → Trevor**: morning summary: what came back, what failed to start, what's waiting on him.

Messages: [`templates/come-online-messages.md`](../templates/come-online-messages.md).

## Spin down (Trevor says EOD, or 6 PM PT at the latest)

EA broadcasts to every bot:

- Start no new work.
- If you have work in progress (a fix, CI run, review round or investigation already under way), finish it, then spin down. Cloud agents already running on it may finish too.
- If you're idle or blocked on Trevor or a review, spin down now.
- Spinning down means: push anything mid-flight, stop your cloud agents, pause your own watch/babysit routines, and tell EA in one line where you stopped.
- Tell Ona Janitor whether your env is still in use (it stops in-use envs rather than deleting them) or can be released.
- PRs already in the merge queue can stay there.
- Don't resume until EA's morning resume.

Ona Janitor stops growing the warm pool and stops released envs, but keeps serving bots that are still finishing until the last one releases or stops its env, then pauses. The other janitors pause their routines; Queue Janitor leaves the queue server and watchdog serving. Efficiency Janitor always runs the day's meta review (efficiency + retro) before pausing if it hasn't run yet, even on an early EOD. Beyond finishing in-flight work, bots start new work past EOD only if Trevor explicitly says so (rule since Dec 8, 2026).

Message: [`templates/spin-down-message.md`](../templates/spin-down-message.md).
