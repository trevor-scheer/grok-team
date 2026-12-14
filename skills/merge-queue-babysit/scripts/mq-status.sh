#!/usr/bin/env bash
# mq-status.sh: read-only merge-queue status for one PR, plus the next action.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: mq-status.sh <pr-number> [--repo OWNER/NAME] [--text] [--exit-code]

Read-only. Reads the PR, its merge-queue bot comment, and (if it was removed for
a conflict) the blocking PR, then prints JSON with an "action" field:

  done              PR is merged, closed, or its queue box is ticked. Stop watching.
  wait              Blocker is still queued. Do nothing.
  requeue           Blocker left the queue or merged, and the PR is mergeable. Post ./queue.
  needs-main-merge  PR conflicts with main (or stays UNKNOWN). Merge main, get CI green, then queue.
  escalate          Anything else (no queue comment, removal reason isn't a PR conflict). Tell the human.

Options:
  --repo R      Repository (default: $MQ_REPO or VantaInc/obsidian)
  --text        Print key: value lines instead of JSON
  --exit-code   Exit with 0 done, 10 wait, 11 requeue, 12 needs-main-merge, 13 escalate
                (default: always exit 0 on success; 1 means the script itself failed)
  -h, --help    Show this help

Environment:
  MQ_REPO            Default repository
  MQ_BOT             Merge-queue bot login (default: merge-queue-prod[bot])
  MQ_MARKER          Marker in the bot's comment (default: <!-- merge-queue:v1 -->)
  MQ_DASHBOARD_URL   Dashboard prefix; PR number is appended (default: https://zippyvanta.vercel.app/prs)
  MQ_RETRIES         Retries when GitHub reports mergeable UNKNOWN (default: 3, 5s apart)

Needs gh (authenticated, e.g. GH_TOKEN) and jq.
EOF
}

REPO="${MQ_REPO:-VantaInc/obsidian}"
BOT="${MQ_BOT:-merge-queue-prod[bot]}"
MARKER="${MQ_MARKER:-<!-- merge-queue:v1 -->}"
DASH="${MQ_DASHBOARD_URL:-https://zippyvanta.vercel.app/prs}"
RETRIES="${MQ_RETRIES:-3}"
FORMAT=json
USE_EXIT=0
PR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --repo) REPO="${2:?--repo needs a value}"; shift 2 ;;
    --text) FORMAT=text; shift ;;
    --exit-code) USE_EXIT=1; shift ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 1 ;;
    *) PR="$1"; shift ;;
  esac
done
[[ "$PR" =~ ^[0-9]+$ ]] || { echo "need a PR number" >&2; usage >&2; exit 1; }
for tool in gh jq; do
  command -v "$tool" >/dev/null || { echo "needs $tool" >&2; exit 1; }
done

# All issue comments on a PR as one JSON array.
comments() {
  gh api --paginate "repos/$REPO/issues/$1/comments?per_page=100" | jq -s 'add // []'
}

# The latest merge-queue bot comment body ("" if none).
mq_body() {
  jq -r --arg bot "$BOT" --arg m "$MARKER" \
    '[.[] | select(.user.login == $bot and (.body | contains($m)))] | last | .body // ""'
}

# Headline after "**Merge queue:**", e.g. "queued — see ..." or "removed — potential merge conflict with #123, ...".
headline() { grep -m1 -E '^\*\*Merge queue:\*\*' | sed -E 's/^\*\*Merge queue:\*\* *//' || true; }

is_queued() { grep -qiE '^- \[x\] Add to merge queue' && echo true || echo false; }

pr_json() { gh pr view "$1" -R "$REPO" --json number,state,mergeable,mergedAt,isDraft,reviewDecision,url; }

# mergeable, retrying while GitHub is still computing it.
mergeable_of() {
  local n="$1" m i
  m="$(gh pr view "$n" -R "$REPO" --json mergeable -q .mergeable)"
  i=0
  while [[ "$m" == "UNKNOWN" && "$i" -lt "$RETRIES" ]]; do
    sleep 5
    m="$(gh pr view "$n" -R "$REPO" --json mergeable -q .mergeable)"
    i=$((i + 1))
  done
  echo "$m"
}

PRJ="$(pr_json "$PR")"
STATE="$(jq -r .state <<<"$PRJ")"
MERGEABLE="$(jq -r .mergeable <<<"$PRJ")"
C="$(comments "$PR")"
BODY="$(mq_body <<<"$C")"
HEAD_LINE="$(headline <<<"$BODY")"
QUEUED="$(is_queued <<<"$BODY")"
LAST_QUEUE_AT="$(jq -r '[.[] | select(.body | test("^\\s*\\./queue\\s*$"))] | last | .created_at // ""' <<<"$C")"
LAST_QUEUE_BY="$(jq -r '[.[] | select(.body | test("^\\s*\\./queue\\s*$"))] | last | .user.login // ""' <<<"$C")"
REASON=""
if [[ "$HEAD_LINE" =~ ^removed ]]; then REASON="$(sed -E 's/^removed[^a-zA-Z0-9]*//' <<<"$HEAD_LINE")"; fi
BLOCKER=""
if [[ "$HEAD_LINE" =~ conflict\ with\ \#([0-9]+) ]]; then BLOCKER="${BASH_REMATCH[1]}"; fi

B_STATE=""; B_QUEUED=""; B_HEAD=""
ACTION=""; WHY=""

if [[ "$STATE" != "OPEN" ]]; then
  ACTION="done"; WHY="PR is $STATE"
elif [[ "$QUEUED" == true ]]; then
  ACTION="done"; WHY="queue box is ticked (check reviews and required CI before calling it queued)"
elif [[ -z "$BODY" ]]; then
  ACTION="escalate"; WHY="no merge-queue comment from $BOT on this PR"
elif [[ -z "$BLOCKER" ]]; then
  ACTION="escalate"; WHY="not queued and the reason isn't a conflict with another PR: ${HEAD_LINE:-<no headline>}"
else
  B_STATE="$(gh pr view "$BLOCKER" -R "$REPO" --json state -q .state)"
  B_BODY="$(comments "$BLOCKER" | mq_body)"
  B_HEAD="$(headline <<<"$B_BODY")"
  B_QUEUED="$(is_queued <<<"$B_BODY")"
  if [[ "$B_STATE" == "OPEN" && "$B_QUEUED" == true ]]; then
    ACTION="wait"; WHY="blocker #$BLOCKER is still queued"
  else
    if [[ "$B_STATE" == "MERGED" ]]; then WHY="blocker #$BLOCKER merged"; else WHY="blocker #$BLOCKER left the queue without merging ($B_STATE)"; fi
    MERGEABLE="$(mergeable_of "$PR")"
    if [[ "$MERGEABLE" == "MERGEABLE" ]]; then
      ACTION="requeue"
    elif [[ "$MERGEABLE" == "CONFLICTING" || "$B_STATE" == "MERGED" ]]; then
      ACTION="needs-main-merge"; WHY="$WHY; PR mergeable is $MERGEABLE"
    else
      ACTION="requeue"; WHY="$WHY; PR mergeable is $MERGEABLE"
    fi
  fi
fi

OUT="$(jq -n \
  --arg repo "$REPO" --argjson pr "$PR" --arg url "$(jq -r .url <<<"$PRJ")" \
  --arg dashboard "$DASH/$PR" --arg state "$STATE" --arg mergeable "$MERGEABLE" \
  --arg review "$(jq -r '.reviewDecision // ""' <<<"$PRJ")" \
  --argjson queued "$QUEUED" --arg headline "$HEAD_LINE" --arg reason "$REASON" \
  --arg blocker "$BLOCKER" --arg b_state "$B_STATE" --arg b_queued "$B_QUEUED" --arg b_headline "$B_HEAD" \
  --arg lq "$LAST_QUEUE_AT" --arg lqby "$LAST_QUEUE_BY" --arg action "$ACTION" --arg why "$WHY" '
  {repo: $repo, pr: $pr, url: $url, dashboard: $dashboard, state: $state, mergeable: $mergeable,
   review_decision: $review, queued: $queued, headline: $headline, removal_reason: $reason,
   blocker: (if $blocker == "" then null else ($blocker | tonumber) end),
   blocker_state: (if $b_state == "" then null else $b_state end),
   blocker_queued: (if $b_queued == "" then null else ($b_queued == "true") end),
   blocker_headline: (if $b_headline == "" then null else $b_headline end),
   last_queue_comment_at: (if $lq == "" then null else $lq end),
   last_queue_comment_by: (if $lqby == "" then null else $lqby end),
   last_queue_comment_age_s: (if $lq == "" then null else ((now - ($lq | fromdateiso8601)) | floor) end),
   action: $action, why: $why}')"

if [[ "$FORMAT" == text ]]; then
  jq -r 'to_entries[] | "\(.key): \(if .value == null then "-" else .value end)"' <<<"$OUT"
else
  echo "$OUT"
fi

if [[ "$USE_EXIT" == 1 ]]; then
  case "$ACTION" in
    done) exit 0 ;; wait) exit 10 ;; requeue) exit 11 ;; needs-main-merge) exit 12 ;; *) exit 13 ;;
  esac
fi
