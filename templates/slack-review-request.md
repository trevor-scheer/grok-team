# Slack review-request draft

Put this in a `needs_input` or `ready_for_review` queue item. **Never send it.** Trevor sends it himself.

Who to ask: work it out from CODEOWNERS / MAINTAINERS / approval-bypass rules on the touched files, plus who wrote the pattern being followed. Name them in the item.

```
Hey <name>, could you take a look at <PR URL>? <One sentence: what it changes and why.> <One sentence: why you: you own <path> / you set up <pattern> in <PR URL>.> CI is green<; it's small: <N> files>. Thanks!
```

Queue item shape:

- `--title "Request review on [#<n>](<PR URL>) from <name>"`
- `--detail` with the draft text and who/why.
- `--link <PR URL>`
- Optional `--approve-deny` if the bot could send it on approval; by default Trevor copies and sends it.
