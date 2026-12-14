---
name: merge-queue-babysit
description: >-
  Use when a PR keeps getting removed from VantaInc/obsidian's Zippy merge
  queue for a "potential merge conflict" with a PR ahead of it (lockfile and
  package.json changes do this most often) and the human asked you to keep
  requeueing it: reading the merge-queue comment, finding the blocker, deciding
  wait / requeue / merge main / escalate, a debounced ./queue script, a
  lockfile-safe main merge, and a bounded watcher routine.
---
# Babysit a PR through the merge queue

Zippy removes a PR when a PR ahead of it in the queue touches the same files. A PR that changes `pnpm-lock.yaml` or a `package.json` conflicts with almost anything else doing the same, so it can bounce out many times. Each time, the blocker has to leave the queue (merge or drop out) before requeueing helps.

## Human gates
- Post `./queue` only when the human asked you to keep requeueing this PR. It posts as their account.
- **Never** `./jump` without the human's explicit go-ahead for that PR. It restarts every job in the queue. You can tell them it's an option; don't use it.
- Never `./dequeue` and never comment on, or touch, any other PR (including the blocker).
- This is the one sanctioned PR-watch routine. Run it only for the requeue job, and delete it as soon as the PR is queued, merged or closed. PR Janitor still handles every other PR notice.

## How Zippy reports state
- The bot is `merge-queue-prod[bot]`. It keeps one comment per PR containing `<!-- merge-queue:v1 -->` and edits it in place. The first line is the headline: `**Merge queue:** ...`.
- **In the queue**: `- [x] Add to merge queue` is ticked and the headline says `queued`. Per the team rules, also check reviews and required CI before telling anyone it's queued.
- **Out**: the box is unticked. `removed — potential merge conflict with #NNN, ahead of it in the queue.` means PR NNN is the blocker. Any other removal reason (failed checks and so on) isn't this skill's job: escalate.
- **The blocker can change between removals.** After one blocker left and we requeued, Zippy removed us again within seconds for a different PR. Re-read the comment every time.
- Commands are PR comments: `./queue`, `./dequeue`, `./jump`, `./repost` (moves the bot comment to the bottom). Ticking the box does the same as `./queue`.
- Dashboard: `https://zippyvanta.vercel.app/prs/<n>` shows queue position (override with `MQ_DASHBOARD_URL`).

## Decision loop
1. Our PR merged or closed, or its box is ticked: **done**. Stop the watcher.
2. No blocker in the headline (reason isn't a conflict with another PR): **escalate** with the reason.
3. Blocker still open and its box ticked: **wait**.
4. Blocker left the queue without merging: **requeue**, unless our PR is now CONFLICTING (then merge main).
5. Blocker merged: check our `mergeable` (retry while UNKNOWN). MERGEABLE: **requeue**. CONFLICTING, or still UNKNOWN after retries: **needs-main-merge**. Don't queue; merge main first.
6. Post at most one `./queue` per run, and none if the last `./queue` on the PR is under 5 minutes old.

## Scripts
In `scripts/` here. They need `gh` (authenticated, for example with `GH_TOKEN`) and `jq`, and take `--repo` (or `MQ_REPO`, default `VantaInc/obsidian`). Each has `--help`.

| Script | What it does |
|---|---|
| `mq-status.sh <pr> [--text] [--exit-code]` | Read-only. Prints JSON: state, mergeable, review decision, queued, headline, removal reason, blocker and its state and queued flag, last `./queue` time and age, and `action` (`done`, `wait`, `requeue`, `needs-main-merge`, `escalate`) with a `why`. `--exit-code` maps them to 0/10/11/12/13. |
| `mq-requeue.sh <pr> [--dry-run]` | Runs the status logic and posts exactly `./queue` only when the action is `requeue` and the debounce (`MQ_DEBOUNCE_SECS`, default 300) allows. Prints one JSON line saying what it did. |
| `mq-main-merge.sh [--dry-run] ...` | Lockfile-safe merge of `origin/main` into the checked-out PR branch (see below). Local only unless `--push`. |

Example:
```bash
S=skills/merge-queue-babysit/scripts
$S/mq-status.sh 123456 --text        # what's going on and what to do
$S/mq-requeue.sh 123456 --dry-run    # what it would post
$S/mq-requeue.sh 123456              # only after the human asked for requeueing
```

## When a main merge is needed
Do it where the full install works (the private registry may not be reachable from the box, so use the dev env from Ona Janitor). Merge commits only; no rebase, no force-push. Commits follow the team author and co-author rule.

1. `git fetch origin +refs/heads/main:refs/remotes/origin/main`, then `git merge --no-ff origin/main`.
2. If `pnpm-lock.yaml` conflicted or changed on main, restore our side with `git checkout HEAD -- pnpm-lock.yaml`. Not `--ours`: on an auto-merged lockfile that hands back git's broken merged copy, and pnpm then re-resolves everything (a ~19k-line diff).
3. `pnpm install --lockfile-only` (add the repo's flags, for example a minimum-release-age override if main's config needs one; never commit a new exclude for it), then the repo's regen scripts (in obsidian, the `scripts/bazel-migration/*.mjs --write` generators).
4. Check the lockfile diff for unrelated version bumps that peer ranges dragged in, and pin them back.
5. Frozen install, then a typecheck. On a fresh env, run the repo's post-pull setup first. Delete untracked leftover package dirs, or pre-push hooks fail.
6. Push, then wait for CI to go green again before requeueing.

`mq-main-merge.sh` runs steps 1 to 5:
```bash
mq-main-merge.sh --dry-run   --pnpm-flags "--config.minimum-release-age=0"   --regen "node scripts/bazel-migration/<generator>.mjs --write"   --check "<typecheck command>"   --author "<Human Name> <human@example.com>"   --trailer "Co-authored-by: Grokbot <grokbot@users.noreply.github.com>"
```
Drop `--dry-run` to run it; add `--push` once you've checked the result. Any non-lockfile conflict stops it with the merge left in progress.

### CI timing after a lockfile change
- Bazel typecheck and lint take about 30 to 60 minutes when the lockfile changes. That's expected, not hung.
- Buildkite has a per-user concurrency gate. Jobs waiting on it look "queued" or pending, not failed. Don't report that as failing CI.

## Watcher routine
Create a routine (routines skill) that runs about every 10 minutes during work hours on weekdays, with an expiry (a day or two, or end of day). It runs the check and wakes you only on an actionable change: requeued, needs a main merge, queued/merged/closed, an odd removal reason, or expired. Otherwise it ends quietly. If the routine can run shell on the box, have it run `mq-requeue.sh` and act on its JSON; otherwise use the prose steps. Template (fill in the angle brackets):

```text
Babysit <REPO> PR #<PR> (<PR URL>) in the merge queue until <DEADLINE, with zone>.
Each run, use gh with GH_TOKEN. Read-only except the one requeue below.
(If you can run shell: <SKILL DIR>/scripts/mq-requeue.sh <PR> --repo <REPO>, then act on its "action" and "posted" fields as below.)
1. If #<PR> is merged or closed, or its merge-queue comment (from merge-queue-prod[bot], containing <!-- merge-queue:v1 -->) shows the "Add to merge queue" box ticked, WakeParent so the parent can delete this routine.
2. Otherwise read the blocker from that comment ("conflict with #NNN"). If the removal reason is anything else, WakeParent with the reason and do nothing else.
3. Read the blocker's state and its merge-queue comment:
   - still queued and not merged: end quietly.
   - left the queue without merging: post exactly ./queue on #<PR>, then WakeParent.
   - merged: check #<PR>'s mergeable status. MERGEABLE: post ./queue and WakeParent. CONFLICTING, or UNKNOWN after a retry: don't queue; WakeParent saying a main merge is needed.
   Never post ./queue more than once per run, and skip it if the last ./queue on #<PR> is under 5 minutes old.
4. If it's past the deadline, WakeParent saying the routine expired.
Never post ./jump or ./dequeue. Post nothing else on GitHub and never touch any other PR. When nothing changed, end quietly.
```

## Keep the human posted
- One attention-queue item for the babysit with `--ref <PR URL>` so it auto-resolves when the PR merges. Update it when the blocker changes, on each requeue, and when you need a main merge or a `./jump` decision. Use `aq activity log` for FYI-only steps.
- When you tell them "removed again", name the new blocker with a full link, and say whether it's still queued.
- When the PR is queued, merged or closed, delete the routine and confirm it's gone.
