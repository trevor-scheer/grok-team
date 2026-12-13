# Bit intake

How a sentence from Trevor becomes an owned piece of work.

```mermaid
flowchart TD
  A[Trevor tells EA something] --> B{Actionable?}
  B -- "no: rule / preference" --> R[Save the rule, restate in future briefs, tell live bots if it changes their work]
  B -- yes --> C{Already owned by a live bot?}
  C -- yes --> D[Forward to the owning bot with full context]
  C -- no --> E[Pick role: implementation / review / investigation / scout]
  E --> F[Pick section: Implementors or PR Reviews]
  F --> G[Write brief from template, with finished-when]
  G --> H[CreateAgent + send brief]
  H --> I[Tell Trevor in one line who's on it]
  I --> J[Track until bot reports done, verify, cull]
```

## Rules of thumb

- **One bit, one bot.** Two unrelated asks get two bots, even if they're small.
- **Ask Trevor only when a decision is genuinely his.** EA launches the standard work flow without asking first.
- **Correct course in the brief, not later.** If Trevor clarifies right after asking ("they didn't stop, they never started"), fold it into the brief before sending.
- **Name related bots.** If another bot is doing similar work (same files, same pattern), say so in the brief with its name and id, and tell the new bot to coordinate.
- **Choose the work venue** in the brief: "small, so use a cloud agent and skip Ona", or "needs full e2e validation, so request an Ona env".
- **Every brief ends with finished-when and "then message me to be culled".**

## Brief checklist

- [ ] Who EA is and who Trevor is (<team> at <work-org>).
- [ ] The task in Trevor's terms, plus relevant links (full URLs).
- [ ] Numbered steps, ending in the standard flow.
- [ ] Where to work (direct / cloud agent / Ona).
- [ ] Related bots and how to coordinate.
- [ ] A Never list of 2–3 anti-jobs for this bot.
- [ ] The team-rules line naming the layers that apply (never a pasted copy of the rules).
- [ ] Rename instruction (`<PR#> <descriptor>`).
- [ ] Finished-when.
