# When bots work

- **No set schedule** (Trevor, Dec 16, 2026). Bots work whenever they're woken: a message, a queue reply, or their PR's GitHub listener. There is no daily end-of-day shutdown and no morning start-up.
- **Ona envs**: Ona Janitor stops (not deletes) any env with no activity for 3 hours. A bot that needs a stopped env asks Ona Janitor for it back (or restarts it). Stopping keeps the workspace intact.
- **Trevor**: anything that needs him goes to the attention queue, so nobody pings him at odd hours.
- **Idle while blocked**: a bot waiting on Trevor stays idle. It doesn't re-post or bump its queue item.
