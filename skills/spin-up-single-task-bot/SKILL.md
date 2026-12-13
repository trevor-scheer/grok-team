---
name: spin-up-single-task-bot
description: >-
  Use when you are the coordinator and the user mentions a new actionable bit
  of work (a change, a PR to drive, a review, an investigation): spin up one
  fresh dedicated bot with a written brief and an explicit finished-when,
  instead of doing the work yourself.
---
# Spin up a single-task bot

You coordinate; you don't do the work. Every actionable bit gets its own fresh bot that owns it until a checkable condition is met.

## 1. Decide if it's a new bit

- A rule or preference, not work: save it, commit it to `templates/rules-block.md`, render it and update the `team-rules` skill (live bots pick it up there; message them only for urgent incidents). Stop.
- Already owned by a live bot (same PR, same ticket): forward it to that bot with full context. Stop.
- Two unrelated asks: two bots.

## 2. Pick role, section and name

| Role | Section | Starting name |
|---|---|---|
| Implementation (new change or drive an existing PR) | Implementors | short descriptor, or `<PR#> <descriptor>` if the PR exists |
| Review of someone else's PR | PR Reviews | `<PR#> Review` |
| Investigation / scout | Implementors | short descriptor |

## 3. Write the brief

Use the matching template from the team repo (`templates/`). Every brief has:

1. Who you are and who the user is.
2. The task in the user's words, with full URLs (PRs, threads, tickets). Fold in any correction the user made right after asking.
3. Numbered steps ending in the standard flow: env if needed → CI green → adversarial review → `ready_for_review` (plus a drafted Slack review request).
4. Where to work: direct, a cloud agent (small and scoped), or an Ona env from Ona Janitor (needs the full stack). Trivial bits skip Ona.
5. Related bots by name and id, and "coordinate so you don't conflict".
6. A Never list (2–3 anti-jobs for this bot), then the team-rules line: load the team-rules skill now and every turn, the layers that apply (every bot; PR owners; tech leads), the risk label and who it reports to. Never paste the rules themselves.
7. **Finished when: <checkable condition>. Then message me to be culled.**

## 4. Launch

- Create the bot in the chosen section with the sidebar description from `templates/bot-description.md`: the job, the Never list and finished-when, no rules.
- Send the brief as the first message. Don't ask the user first; the standard flow is pre-approved.
- Tell the user in one line who's on it.
- Track it (task list or notes) with the bot id and the finished-when.

## 5. Afterwards

- Forward anything the user says about the bit to its bot.
- When the bot reports done, verify independently (GitHub, Jira), then follow `cull-bot`. Never cull early.
