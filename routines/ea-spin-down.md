# EA: spin down (EOD, or 6 PM PT safety net)

**Triggers:** Trevor says "EOD" in EA's chat, or the 6 PM PT workday routine finds bots still running.

**Prompt (paraphrased):**

> If Trevor already called EOD today and the spin-down already went out, stop. Bots with work in progress finish it, then spin down; nothing new starts after EOD.
>
> Otherwise send every working bot the spin-down message. Tell Ona Janitor to stop growing the warm pool, stop envs released tonight, stop (not delete) envs still in use, and pause its routines. Tell PR Janitor, Jira Janitor, Retro Janitor, Efficiency Janitor and Queue Builder to pause their routines (Retro Janitor runs the day's retro scan first if it hasn't run yet). Collect the replies and give Trevor a short summary of what's waiting on him tomorrow.

See [`templates/spin-down-message.md`](../templates/spin-down-message.md).
