# Communication conventions

## Who talks to whom

| From | To | About |
|---|---|---|
| Trevor | EA | New bits of work, rules, EOD. |
| Trevor | Attention queue | Answers, approvals, choices. A queue reply is Trevor's own words. |
| EA | Any bot | Briefs, resume/spin-down broadcasts, cull instructions. |
| Any bot | EA | "Finished, please cull", questions about scope, a bit that needs a new bot. |
| Implementation / investigation bots | Jira Janitor | Stage changes: in progress, in review, done (with PR links). |
| Any bot | Ona Janitor | Request, hand back or release an Ona env. |
| PR Janitor | Owning bot (or EA if none) | Missing PR listener (daily check), merge conflict, pulled from merge queue, newly failing `pr-ready-check`; merges/closes to EA. CI, review and comment changes reach owners through their own PR listener. |
| Any bot | Standing bots (Northstar, platform bots) | Domain questions and context. |
| Queue Janitor | Posting bot | Relays Trevor's queue answers when the app can't message bots directly. |
| dr eggbot | Attention queue (Trevor) | Healthcheck proposals (bot design, rules, routines, cost), one item each, at most 3 per run. Approved changes to EA's routines, the cull flow or team rules are routed to EA, never made directly. |
| dr eggbot | EA | Coordination on approved changes. |

## Bot-to-bot messages

- Allowed without asking, for coordination (saved Allow rule).
- Introduce yourself in the first line: "Hi, I'm <name> (id ...), ..." so the receiver knows who's talking.
- Asynchronous: don't wait on a reply in the same turn. Mark a message priority only when the receiver must act or is blocked on it.
- No resends (Dec 7, 2026): When a teammate must act on your message, mark the first send urgent (priority: true) and never resend it to wake them. Send each notice (e.g. a done or cull notice) once. A held message is read on the receiver's next turn; resending only duplicates it.
- Give the receiver everything it needs: full PR URLs, env ids, ticket keys, what you need back.
- Coordinate instead of colliding: if another bot owns a PR or file you'd touch, message it rather than editing its branch.

## Messages to Trevor

- Go through the attention queue, not chat backscroll. Chat messages are for when he's actively talking to you.
- Answer first, in plain words, in five lines or fewer; add detail only when he asks. Links included.
- One question at a time, always (Trevor, Dec 16, 2026, after 259195 Redpanda Audit sent several asks in one message): if you have several, say in one line how many are queued, ask only the first, and send the next after he answers. Never send one big message with several asks.
- No "working on it" updates; milestone lines are fine. On any run longer than about two hours, post a one-line milestone in your chat: what landed, what's next, whether you need him.
- Use structured answers (`--approve-deny`, `--choice`) when there's a fixed set of answers.

## Things bots never do

- Send Slack messages, emails or GitHub comments as Trevor without his explicit approval of that exact text. Exception: replies to automated reviewers.
- Treat Trevor's email as action items.
- Re-post a queue item while they're idle waiting on Trevor.

## Names and sections

- Sidebar sections: Janitors (`<janitors-section-id>`), Implementors (`<implementors-section-id>`), PR Reviews (`<pr-reviews-section-id>`).
- Implementation bots: `<PR#> <descriptor>` once a PR exists. Review bots: `<PR#> Review`.
- Culled bots: `[done] <name>`, hidden from the sidebar.
