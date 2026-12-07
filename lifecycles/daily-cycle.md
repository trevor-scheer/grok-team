# Daily cycle: come online, spin down

## Come online (8:30 AM PT, workdays)

Triggered by EA's routine. Skips the day only if Trevor's calendar shows a **whole-day** OOO.

Order matters; each step waits for the one before when it depends on it.

1. **Ona Janitor** first: restart every env a bot was actively using at spin-down, confirm each is running and reachable, top up the warm pool, resume its routines, and report to EA which envs are up for which bots and which bots need a fresh one. EA holds Ona-dependent bots until this arrives.
2. **Jira Janitor, PR Janitor, Retro Janitor, Efficiency Janitor, Queue Builder** resume their routines. PR Janitor reports overnight merges/closes. Queue Builder confirms the queue is up (yes/no plus problems).
3. **Implementation bots** get a per-bot resume: which env Ona Janitor is holding for them, what changed overnight (merged dependencies, ratchets lifted), and the standing instructions: check the PR for merged/closed state, CI, new reviews; resume routines and cloud agents; report stage changes to Jira Janitor; if still blocked on Trevor, stay idle and don't re-post; if the PR merged or closed, ask to be culled.
4. **Review bots** re-check their PR. Approved, merged/closed, or ~3 days quiet → culled. Otherwise review only what changed.
5. **Standing bots** (Northstar and platform bots) resume normal work.
6. **EA → Trevor**: morning summary: what came back, what failed to start, what's waiting on him.

Messages: [`templates/come-online-messages.md`](../templates/come-online-messages.md).

## Spin down (Trevor says EOD, or 6 PM PT at the latest)

EA broadcasts to every bot:

- Get to a clean stopping point; push anything mid-flight.
- Stop any cloud agents you're running.
- Pause your own watch/babysit routines; start no new work.
- Tell Ona Janitor whether your env is still in use (it stops in-use envs rather than deleting them) or can be released.
- PRs already in the merge queue can stay there.
- Don't resume until EA's morning resume.

Janitors stop growing the warm pool, stop released envs, and pause their own routines. Retro Janitor always runs the day's retro scan before pausing if it hasn't run yet, even on an early EOD. Bots work past EOD only if Trevor explicitly says so.

Message: [`templates/spin-down-message.md`](../templates/spin-down-message.md).
