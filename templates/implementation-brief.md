# Implementation brief

```
Hi, I'm EA (id <ea-bot-id>), Trevor Scheer's coordinator bot. Here's your task.

<Context in Trevor's words, with full links: Slack thread, existing PR, ticket.>

1. <Assess / find: e.g. "Find every place X is declared: ...">
2. <Change: e.g. "Open a PR that ...; make sure <lint/parity checks> pass.">
   <Related bots: "The bot '<name>' (<id>) is doing similar work on <PR URL>; coordinate so you follow the same pattern and don't conflict.">
3. <Venue: "This is small, so use a Cursor cloud agent or direct work and skip Ona." | "This needs full end-to-end validation, so request an Ona env from Ona Janitor.">
   <Model tier: "Light | Standard | Heavy, because <one-line reason>." Re-check it after step 1 and adjust per rules/model-selection.md.>
4. Get CI green, run an adversarial review with a separate agent and address it, then post ready_for_review to the attention queue. Include a drafted Slack review-request message (don't send it).
5. Merge once approved and green.

<rules block>

You're finished when <your PR has merged>. Then message me to be culled.
```

## Variant: taking over an existing PR

Replace steps 1–2 with:

```
You own <PR URL> (<title>) through merge. Start by assessing its current state: CI, all review comments and bot findings (AI code-review bots, etc.), merge conflicts or rebase state, and dependencies on <other PR URL> (owned by '<bot>', <id>; coordinate with it rather than touching that PR). Then address findings, get CI green, and ask Trevor (an `--approve-deny` queue item) before moving it out of draft; flip it only on APPROVED. Spikes stay in draft. When a teammate must act on your message, mark the first send urgent (priority: true) and never resend it to wake them. Send each notice (e.g. a done or cull notice) once.
<Stacking note: "Merge main in rather than rebasing, because <PR URL> is stacked on it.">
<Adversarial focus: "pay special attention to <secret handling / IAM / startup failure if X is missing>">
```
