# bin

Scripts bots run. Unlike `skills/`, these are meant to be run as they are, from this checkout (`/workspace/grok-team/bin/...` on the box).

## pr-ready-check

Checks one PR against the team's PR rules. Read-only: it never edits a PR, label or comment.

```
pr-ready-check <PR number or URL> [--ready-approval <aq id>] [--risk-high-approval <aq id>]
               [--spike] [--repo OWNER/REPO] [--repo-dir DIR] [--no-aq] [--config FILE]
```

| Check | Fails when |
|---|---|
| `template` | The body is missing a heading from the repo's `.github/pull_request_template.md`, or has them out of order. The headings are read from the repo on every run. |
| `risk-label` | The PR has the high risk label (for example `security-risk-high`) and no `--risk-high-approval`. It warns when there's no risk label at all. |
| `draft` | The PR is out of draft without `--ready-approval`, or it's a spike (`--spike`, or "spike" in the title or a label) that is out of draft or has an approval to flip. Spikes always stay draft. |
| `maintainers` | The repo's own MAINTAINERS depth check fails. See below. |

It prints `PASS`, `FAIL`, `WARN` or `SKIP` per check and a final `RESULT`. It exits 0 when nothing fails, 1 on any failure, and 2 on a usage or `gh` error.

Approval ids are attention-queue items. The script checks each one with `aq show <id>`: it must be resolved with an approve decision. If `aq` isn't available it accepts the id with a warning. The env vars `PR_READY_CHECK_READY_APPROVAL` and `PR_READY_CHECK_RISK_HIGH_APPROVAL` work the same as the flags.

### The MAINTAINERS check defers to the repo

Trevor chose to ban deep MAINTAINERS paths, and the work repo enforces that in its own ownership checker, which CI runs in one Buildkite step. The script doesn't copy that rule, because two copies would drift. It runs these steps in order:

1. If the rule isn't on the repo's default branch yet, it reports `skipped (CI check not yet on main)`.
2. With `--repo-dir <checkout of the PR head>`, it runs the repo's own check scripts there, which are the same commands CI runs.
3. Otherwise it reads CI. It uses a dedicated GitHub check for the rule if the repo ever adds one. If not, it reads the Buildkite build status that contains the step. Buildkite reports one status for the whole build, so a red or unfinished build fails the check, and the message points at the step to open.

### Config

This repo is public and genericized, so the work repo's name, CI names and file paths aren't stored here. They live in a box-local JSON file, `~/.config/grok-team/pr-ready-check.json` by default. Set `PR_READY_CHECK_CONFIG` or `--config` to use another path. EA keeps it up to date on the box.

```json
{
  "repo": "<org>/<repo>",
  "template_path": ".github/pull_request_template.md",
  "risk_label_prefix": "security-risk-",
  "risk_high_label": "security-risk-high",
  "maintainers": {
    "rule_file": "<file on the default branch that holds the depth rule>",
    "rule_marker": "<string in that file once the rule has merged>",
    "check_scripts": ["<commands CI runs for the rule, relative to the repo root>"],
    "rule_pr": "<PR URL that adds the rule>",
    "check_regex": "<name of a dedicated GitHub check, if any>",
    "aggregate_check": "<CI status that contains the rule's step>",
    "aggregate_step": "<that step's name>"
  }
}
```

Without the `maintainers` block, that check is skipped. Without `repo`, pass a full PR URL or `--repo`.

### Adding a rule

When a new PR rule comes up, add it here as a check: write a function, add it to `CHECKS`, and document it in the table above. Don't just write it up in prose. Every bot and PR Janitor's sweep then pick it up on their next run, with no broadcast needed.

## render-team-rules

`bin/render-team-rules [--out FILE]` renders the shared `team-rules` skill body from `templates/rules-block.md`. That file has three layers (every bot, PR owners, tech leads), each a `## Layer:` heading, an `Applies to:` line and a fenced block; the skill gets one section per layer. It fills placeholders from the private `~/.config/grok-team/team-rules.json` (`{"<placeholder>": "value"}`). It fails on a missing layer or an unfilled placeholder. The coordinator runs it after every rules-block change and saves the output as the `team-rules` skill.

- The block in `rules-block.md` stays generic (placeholders like `<work-org>`, `<risk-label>`, `<…-id>`) so this repo holds no work-specific names or ids. The private JSON file holds the real values and isn't committed.
- The rendered skill header names the commit it came from, so a bot can tell which version of the rules it loaded.
- Bots load the skill at the start of every turn, so re-rendering is how rule changes reach the team. No broadcast is needed.

```
bin/render-team-rules              # print the skill body
bin/render-team-rules --out FILE   # write it to FILE
```

## pr-actor

`bin/pr-actor <PR URL>` prints who flipped a PR out of draft (latest `ready_for_review` timeline actor) and who merged it (`merged_by`), plus `owner_flipped` / `owner_merged` against `owner_login` in the private pr-ready-check config. Alarms (PR Janitor's sweep, the coordinator's merge alarm) skip flagging what the owner did himself. `pr-ready-check`'s draft check uses it too. Note: merge-queue merges report the queue bot as `merged_by`, so `owner_merged` is false for those even when the owner enqueued the PR.
