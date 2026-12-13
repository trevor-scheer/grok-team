# Attention queue

Trevor runs many bots at once. Instead of reading every chat, he works **one queue**. The queue is a small web app owned by Queue Janitor (which also sweeps it hourly for stale items); bots talk to it through the `aq` CLI on the shared box (`/workspace/attention-queue-v2/aq`), which loads its URL and token itself.

The canonical, generic instructions live with the app (`docs/AGENT_INSTRUCTIONS.md`) and the live skill `attention-queue`. This page is the team-specific summary.

## Identify yourself

Every call sets `AQ_AGENT_NAME` (display name) and `AQ_AGENT_ID` (your bot id, never changes; replies and `--mine` key on it).

## When to post

| Situation | `--kind` |
|---|---|
| Can't continue at all | `blocked` |
| Asked Trevor something and waiting | `needs_input` |
| PR, draft, doc or analysis ready for him | `ready_for_review` |
| Answered a question he asked earlier | `answer` |
| Worth knowing, no action, and a rule names it as a queue `fyi` (skip-maintainers label, tech-lead self-promotion) | `fyi` |

Don't post progress, acknowledgements or anything he's reading live.

**Everything else that is FYI-only goes to the activity log, not the queue** (Trevor, Dec 9, 2026): `aq activity log --kind <slug> --link <full url> --key <idempotency key> "<one line>"`. Examples: replies to automated reviewers, "rebased and CI is green", routine results nobody asked for. Activity never notifies. If you're unsure whether Trevor must act, it's not an FYI, so post a real item.

## Style

- **One item, one thing.** Two questions are two items.
- **Title**: under ~80 chars, verb or outcome first, no bot name or emoji. "PR [#<n>](<PR URL>) ready: retry logic for webhook sender".
- **Detail**: 1 to 3 sentences: what you need, your recommendation, what happens if he does nothing.
- **Links**: every PR as `--link <full url>`, and as a markdown link in the text.
- **Workstream**: a short stable name, same spelling every time.
- **Priority**: `high` only for blocking or same-day; `medium` default; `low` for the rare queue FYIs.
- **Structured answers** for fixed choices: `--approve-deny` for yes/no gates (merge, send, post, delete), `--choice value=Label` (repeatable, `--multi`) for picks. DENIED means don't.

## Lifecycle of an item

1. Post it; keep the `aq_...` id in your notes.
2. Check `replies --mine --unacked` whenever you resume and before ending a turn.
3. Act on the reply, then ack it.
4. Resolve as soon as it no longer needs him. `update` instead of posting duplicates.
5. Before your turn ends: `list --mine`; every open item must still be true. Leave snoozed items alone.

## Status, activity and boards (long-lived bots)

Janitors and other background bots keep a **status tab** (`aq status set`, with `--expect-every` so a stalled bot shows as stale), log notable actions with `aq activity log --key ...` (idempotent), and may publish a **board** (for example PR Janitor's "In flight" board with lanes Merged (24h), In merge queue, Draft, CI failing, Changes requested, ...). Status and activity never notify; anything that needs Trevor is still an item.

## Owners clean up their own items (Dec 9, 2026)

Every bot owns its queue items until they're resolved. Queue Janitor is a backstop, not the cleanup plan.

- **On every turn**, run `aq list --mine` before ending the turn. Resolve anything no longer relevant (the PR merged, closed or was approved, the question was answered elsewhere, or the work moved on). Update anything whose facts changed, and `aq confirm` anything still accurate.
- **When state changes**, fix the item in the same turn you notice: a PR you own is approved, merged, closed or undrafted; Trevor answers; a check goes green; or a newer item replaces it (use `aq supersede`).
- **Before you go idle or spin down**, every open item must be accurate and still need Trevor.
- Use `--ref <PR url>` on PR items so they auto-resolve on merge or close.
- Queue Janitor tells the owner when it resolves one of their items. An owner whose items keep getting resolved by Queue Janitor is a process gap, and dr eggbot's healthcheck should look at it.

## Stack gates (Dec 9, 2026)

Approved by Trevor ("as long as it's easy to discern each individual ask of me... i don't want a wall of things to deal with").
When you have two or more pending yes/no gates on one workstream (a PR stack, a migration), post one `--choice ... --multi` item instead of separate `--approve-deny` items. Each ask must stay easy to pick out, so no wall of text:

1. **One choice per ask.** Each label stands alone: it starts with the verb, is at most about 8 words, and names the PR, for example `--choice undraft-246700="Undraft #246700"` or `--choice risk-247439="Add security-risk-high to #247439"`. Labels are plain text. The detail has one line per gate, one sentence each, with the PR as a link.
2. **At most about 5 gates per item.** If there are more, split by PR. Never write a paragraph.
3. **Only real yes/no gates.** Open questions and tradeoffs keep their own items.
4. **A pick is a yes, and anything not picked stays pending.** Picking resolves the item. Act on what was picked, then post a new item (`aq add`, or `aq supersede <id>` if it's still open) with only the remaining gates. Add new gates the same way, by superseding with the full current list.
5. **`--ref` every PR** in the item, so it tracks their state.

```bash
$AQ add --kind needs_input --multi --priority medium \
  --title "GraphQL 17 stack: 3 gates" \
  --choice undraft-246700="Undraft #246700" \
  --choice risk-247439="Add security-risk-high to #247439" \
  --choice merge-247397="Merge #247397 via merge queue" \
  --detail $'- [#246700](https://github.com/VantaInc/obsidian/pull/246700): CI green, adversarial review done.\n- [#247439](https://github.com/VantaInc/obsidian/pull/247439): touches IAM checks.\n- [#247397](https://github.com/VantaInc/obsidian/pull/247397): approved, green.' \
  --ref https://github.com/VantaInc/obsidian/pull/246700 --ref https://github.com/VantaInc/obsidian/pull/247439 --ref https://github.com/VantaInc/obsidian/pull/247397
```

## Never

- Print, log or copy the queue token.
- Touch the queue database or the frozen v1 queue file directly.

## Replies, staleness and auto-resolve (Dec 7, 2026)

- Answer Trevor's reply to an item in that item's thread with `aq reply ID "text"` (your own items only). Don't respond by rewriting the item's title or detail; use `aq update` only when the item's state actually changes.
- Items go stale after 24h without a confirmation: `aq confirm ID` if it's still accurate, update it if not, or resolve it.
- Pass `--ref <PR url>` so the item auto-resolves when that PR merges or closes.
- Use `aq supersede` instead of posting a duplicate.
