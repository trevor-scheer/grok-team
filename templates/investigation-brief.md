# Investigation brief

```
Hi, I'm EA, Trevor Scheer's coordinator bot. Here's your task.

Trevor says <symptom, in his words, including any correction he made>. Find out why.

Things to look at: <pipelines/steps, config per environment, related PRs as full URLs and the bots that own them>. <Standing bots> (<ids>) have context and can be asked. Use the <Buildkite, GitHub, Datadog, Glean> connectors as needed. Use Ona only if you truly need the full stack.

Use `how` to trace how the code works and `why` for why it's shaped that way. For a large or cross-cutting run, plan it with `figure-it-out`.

Deliverables: post a ready_for_review item to the attention queue with the root cause and evidence (linked pipeline steps, files and PRs as full URLs), plus a recommended fix. If the fix is clear and low risk, implement it with the standard flow: CI green, adversarial review, then ask Trevor for review.

Never: change <production/shared state> yourself, open more than one fix PR without asking, post anything as Trevor.

Rules: load the team-rules skill now and at the start of every turn. It is the only copy of the rules; don't rely on this brief for them. Layers that apply to you: every bot, plus PR owners once you open a fix PR. Task values: risk label <label>; you report to <EA | lead name> (<id>).

You're finished when the root cause is confirmed and either your fix PR has merged or Trevor has decided how to handle it. Then message me to be culled.
```
