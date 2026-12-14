#!/usr/bin/env bash
# mq-requeue.sh: run mq-status.sh and post "./queue" only when it says requeue.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: mq-requeue.sh <pr-number> [--repo OWNER/NAME] [--dry-run]

Runs mq-status.sh. Posts exactly one "./queue" comment on the PR only when:
  - the action is "requeue", and
  - the last "./queue" comment on the PR is older than the debounce window.
Otherwise it posts nothing. It never posts ./jump or ./dequeue and never touches
another PR. The comment posts as whoever gh is authenticated as (the human), so
only run it without --dry-run when the human asked for requeueing.

Prints one JSON line: {"action", "why", "posted", "note", ...}.

Options:
  --repo R      Repository (default: $MQ_REPO or VantaInc/obsidian)
  --dry-run     Decide and print, but never post
  -h, --help    Show this help

Environment:
  MQ_DEBOUNCE_SECS   Minimum age of the last ./queue before posting again (default: 300)
  Plus everything mq-status.sh reads (MQ_REPO, MQ_BOT, MQ_DASHBOARD_URL, ...).
EOF
}

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="${MQ_REPO:-VantaInc/obsidian}"
DEBOUNCE="${MQ_DEBOUNCE_SECS:-300}"
DRY=0
PR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --repo) REPO="${2:?--repo needs a value}"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 1 ;;
    *) PR="$1"; shift ;;
  esac
done
[[ "$PR" =~ ^[0-9]+$ ]] || { echo "need a PR number" >&2; usage >&2; exit 1; }

S="$("$HERE/mq-status.sh" "$PR" --repo "$REPO")"
ACTION="$(jq -r .action <<<"$S")"
AGE="$(jq -r '.last_queue_comment_age_s // ""' <<<"$S")"
POSTED=false
NOTE=""

if [[ "$ACTION" != requeue ]]; then
  NOTE="action is $ACTION; nothing to post"
elif [[ -n "$AGE" && "$AGE" -lt "$DEBOUNCE" ]]; then
  NOTE="last ./queue is ${AGE}s old (< ${DEBOUNCE}s); skipped"
elif [[ "$DRY" == 1 ]]; then
  NOTE="dry run: would post ./queue on $REPO#$PR"
else
  gh pr comment "$PR" -R "$REPO" --body './queue' >/dev/null
  POSTED=true
  NOTE="posted ./queue on $REPO#$PR"
fi

DRY_JSON=false
[[ "$DRY" == 1 ]] && DRY_JSON=true
jq -c --argjson posted "$POSTED" --arg note "$NOTE" --argjson dry "$DRY_JSON" \
  '{pr, url, dashboard, action, why, blocker, blocker_state, mergeable, last_queue_comment_age_s, dry_run: $dry, posted: $posted, note: $note}' <<<"$S"
