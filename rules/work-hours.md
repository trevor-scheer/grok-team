# Work hours

- **Hours**: 8:30 AM to 6 PM Pacific, on workdays.
- **Come online**: an EA routine at 8:30 AM PT on workdays. It checks Trevor's calendar and skips the day only for a **whole-day** OOO. Part-day OOO doesn't stop bots. Bots come online in a fixed order; see [`lifecycles/daily-cycle.md`](../lifecycles/daily-cycle.md).
- **EOD**: when Trevor calls EOD, EA sends the spin-down. A 6 PM PT routine is the safety net if he hasn't.
- **Finish in-flight work (since Dec 8, 2026)**: Work already in progress at EOD keeps going until it reaches its natural end (the current fix, CI run, review round or investigation), then that bot spins down. Nothing new starts after EOD, and a bot that's idle or blocked on Trevor or a review spins down right away. Each finishing bot tells EA and Ona Janitor when it's done and then spins down.
- **Ona envs** still in use at EOD are **stopped, not deleted**, so they can be restarted in the morning with their workspace intact.
- **After hours**: beyond finishing in-flight work, bots start new work past EOD only if Trevor explicitly says so.
- **Idle while blocked**: a bot waiting on Trevor stays idle. It doesn't re-post or bump its queue item, in the morning or otherwise.
- **Morning summary**: once everyone is up, EA sends Trevor what came back, anything that failed to start, and what's waiting on him.
