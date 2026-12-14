#!/usr/bin/env bash
# mq-main-merge.sh: merge origin/main into the current branch for a lockfile-heavy pnpm PR.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: mq-main-merge.sh [--base BRANCH] [--regen CMD]... [--check CMD]... [--pnpm-flags FLAGS]
                        [--author "Name <email>"] [--trailer "Key: value"]... [--push] [--dry-run]

Run from the PR branch's checkout (e.g. on the full-stack dev env). Steps:
  1. git fetch origin <base>, then git merge --no-ff --no-commit origin/<base>
     (merge commits only: never rebase, never force-push).
  2. pnpm-lock.yaml: if it conflicts or changed on the base, restore OUR side with
     "git checkout HEAD -- pnpm-lock.yaml" (NOT --ours, which can hand back git's
     broken auto-merged copy), then "pnpm install --lockfile-only <flags>".
  3. Each --regen CMD in order (repo-specific generators that rewrite tracked files).
  4. pnpm install --frozen-lockfile <flags>, then each --check CMD (e.g. a typecheck).
  5. Commit the merge (with --author and --trailer lines) and, with --push, git push.
Any other conflicted file stops the script before committing, with the merge left
in progress for you to resolve (or "git merge --abort").

Options:
  --base B          Base branch (default: main)
  --regen CMD       Shell command to run after the lockfile regen (repeatable)
  --check CMD       Shell command that must pass before committing (repeatable)
  --pnpm-flags F    Extra flags for both pnpm installs (e.g. "--config.minimum-release-age=0")
  --author A        Commit author, "Name <email>" (default: git config)
  --trailer T       Commit trailer line, e.g. "Co-authored-by: Bot <bot@example.com>" (repeatable)
  --push            git push after committing (default: leave it local)
  --dry-run         Print the steps without changing anything
  -h, --help        Show this help
EOF
}

BASE=main; PNPM_FLAGS=""; AUTHOR=""; PUSH=0; DRY=0
REGEN=(); CHECKS=(); TRAILERS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --base) BASE="${2:?}"; shift 2 ;;
    --regen) REGEN+=("${2:?}"); shift 2 ;;
    --check) CHECKS+=("${2:?}"); shift 2 ;;
    --pnpm-flags) PNPM_FLAGS="${2:?}"; shift 2 ;;
    --author) AUTHOR="${2:?}"; shift 2 ;;
    --trailer) TRAILERS+=("${2:?}"); shift 2 ;;
    --push) PUSH=1; shift ;;
    --dry-run) DRY=1; shift ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 1 ;;
  esac
done

run() { echo "+ $*"; [[ "$DRY" == 1 ]] || bash -c "$*"; }

git rev-parse --is-inside-work-tree >/dev/null
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[[ "$BRANCH" != "$BASE" ]] || { echo "on $BASE; check out the PR branch first" >&2; exit 1; }
[[ -z "$(git status --porcelain --untracked-files=no)" ]] || { echo "working tree has uncommitted changes" >&2; exit 1; }

run "git fetch origin +refs/heads/$BASE:refs/remotes/origin/$BASE"
LOCK_TOUCHED=0
if [[ "$DRY" == 1 ]]; then
  echo "+ git merge --no-ff --no-commit origin/$BASE"
  if git diff --name-only "HEAD...origin/$BASE" 2>/dev/null | grep -qx pnpm-lock.yaml; then
    LOCK_TOUCHED=1
    echo "(pnpm-lock.yaml changed on $BASE: would restore HEAD's copy and regenerate)"
  fi
else
  git merge --no-ff --no-commit "origin/$BASE" || true
  git rev-parse -q --verify MERGE_HEAD >/dev/null || { echo "nothing to merge: already up to date"; exit 0; }
  if git diff --name-only --diff-filter=U | grep -qx pnpm-lock.yaml \
     || git diff --cached --name-only HEAD | grep -qx pnpm-lock.yaml; then
    LOCK_TOUCHED=1
  fi
fi

if [[ "$LOCK_TOUCHED" == 1 ]]; then
  run "git checkout HEAD -- pnpm-lock.yaml"
  run "pnpm install --lockfile-only $PNPM_FLAGS"
fi
for c in "${REGEN[@]}"; do run "$c"; done

if [[ "$DRY" != 1 ]]; then
  OTHER="$(git diff --name-only --diff-filter=U | grep -vx pnpm-lock.yaml || true)"
  if [[ -n "$OTHER" ]]; then
    echo "Other conflicts need a hand resolution (merge left in progress):" >&2
    echo "$OTHER" >&2
    exit 2
  fi
fi

run "pnpm install --frozen-lockfile $PNPM_FLAGS"
for c in "${CHECKS[@]}"; do run "$c"; done

run "git add -u"
MSG="Merge origin/$BASE into $BRANCH"
if [[ ${#TRAILERS[@]} -gt 0 ]]; then
  MSG+=$'\n'
  for t in "${TRAILERS[@]}"; do MSG+=$'\n'"$t"; done
fi
if [[ "$DRY" == 1 ]]; then
  echo "+ git commit ${AUTHOR:+--author \"$AUTHOR\"} -F - <<'EOF'"
  echo "$MSG"
  echo "EOF"
else
  git commit -q ${AUTHOR:+--author "$AUTHOR"} -m "$MSG"
  git log -1 --format='%h %an <%ae> %s'
fi
if [[ "$PUSH" == 1 ]]; then run "git push origin HEAD:$BRANCH"; fi
echo "Done. After pushing, wait for CI to go green before requeueing."
