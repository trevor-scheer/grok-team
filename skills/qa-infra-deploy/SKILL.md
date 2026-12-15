---
name: qa-infra-deploy
description: >-
  Use when a VantaInc/obsidian branch or PR needs a manual deploy to QA infra
  (app deploy, Buildkite infra/Terraform deploy for core, crypto-service or
  service bundles, or infra then app for a new service), or when a test
  service must be torn down and QA infra returned to main: choosing which
  pipeline, checking claims and deploy locks (take stale ones, ask in thread on
  fresh ones), claiming, triggering, watching, verifying, collecting evidence,
  tearing down, releasing (unlock the key, re-enable the app workflow, ✅ on
  the claim).
---
# Deploy a VantaInc/obsidian branch to QA infra

QA infra is a test run, never the target. Code and config in the PR must work for every deployment environment; nothing in it may be QA-infra-only.

## Which deploy do you need? (decide first)
QA infra's GitHub Actions infra workflows moved to Buildkite (Francis Tian, #eng-qa-infra-ops, Dec 11: https://vantahq.enterprise.slack.com/archives/C08G790PSQY/p1797037217833369). All QA pipelines: https://buildkite.com/VantaInc?filter=qa
- **App deploy only** (Buildkite `qa-infra-deploy`, sections 3–5): the branch changes only app code, images or task env for services that already exist in QA infra.
- **Core infra, then app deploy** (Buildkite `qa-infra-infra-deploy-core` with `DEPLOY_ACTION=apply`, then `qa-infra-deploy`; sections 9–10): the branch touches `infra/**` (core aws/ecr/cloudflare projects) or `services.yml`, e.g. a new service, ECR repo, IAM, KMS, target groups or SSM parameters. Infra first, then the app deploy of the same SHA. The GitHub Actions workflow `core-platform-qa-infra-infra-deploy-core.yml` is **deleted** (https://github.com/VantaInc/obsidian/pull/250756, merged Dec 11); don't look for it.
- **Crypto-service infra**: Buildkite `qa-infra-infra-deploy-crypto-service` (`DEPLOY_ACTION=apply`, lock key `qa-infra-infra-deploy-crypto-service`). Same model as core: plan by default, lock outlives a manual apply.
- **Service-bundle infra**: Buildkite `qa-infra-deploy-service-bundle` with `SERVICE_BUNDLES=<names>` (comma/space separated, or `all`; e.g. `ctm`, `hello-world`, `s2s-auth`) and `DEPLOY_ACTION=apply` (default `plan`; any other value fails). Lock key `qa-infra-deploy-service-bundle`.
- **Frontend QA deploy**: Buildkite `frontend-release`. A UI build shows the input step "Configure QA frontend deployment" with `input_dry_run`: `true` = build artifacts only, `false` = deploy to QA infra (the only QA environment; Trevor, Dec 14). The input step has `if: build.source == "ui"`, so an API-created build does not get it; what such a build does instead is [unverified], so check its steps before relying on it.
- When unsure, diff the branch against `main` for `infra/**` and `services.yml`; any change there means infra first.
- **Always plan first.** A build of any infra pipeline without `DEPLOY_ACTION=apply` only plans and takes no lock. Review the plan, then start a separate apply build.
- Claim what you'll run in `#eng-qa-infra-ops`: "taking app deploys", or "taking app and infra deploys". An infra claim covers holding the infra deploy lock for the test window (it replaces pausing the GitHub Actions Terraform workflow, which Trevor said needs no separate announcement, Dec 7).
- **Tearing a test service back down** is its own flow: section 10. Plan for it before you deploy a new service, because `main` cannot remove it.

## Human gates
The human (Trevor) owns posting the claim in Slack (or approving you posting it as him) and disabling shared CD workflows. Once he has approved the claim post, taking over another person's claim (and releasing their deploy lock) follows the age rule in section 2 step 3 and needs no extra ask. Prepare these and ask through the attention queue. Never post a claim or disable a shared workflow on your own.
Taking and releasing the infra deploy lock with your own builds is part of an approved infra claim. Release is part of the job and needs no extra ask (Trevor, Dec 9): when you're done, unlock your keys, re-enable the app workflow (section 6) and add a ✅ reaction to your own claim. No done note in the thread.

## Before an infra apply from a branch
`assert_moving_forward.sh` blocks branches that are behind or diverged from the last deployment (`qa-infra-infra-aws` for core), with no skip flag. Merge latest `main` into the branch (plain merge, never force-push) right before applying, and re-merge if another `main` infra deploy lands first. Check the lock (section 2a) right before you start the apply build.

---

Based on `qa-infra-deploy` #54 (PR #240562, `b852932`, Dec 7 2026), Trevor's Router RFC spike builds (Dec 13–14: `qa-infra-infra-deploy-core` #36–#45, `manually-lock-or-unlock-key` #87–#96), the Dec 11 Slack thread above, and the repo files named below.
Labels: **[verified]** = read in the repo or seen in a real run; **[unverified]** = inferred, not tested.

## 0. Facts about the environment
- QA infra is a single AWS account, `443370698712`, in one region, `us-east-1`. Its ECS cluster is `main-cluster`, and other clusters such as `hello-world-cluster` and `sandbox-cluster` are also stabilized. [verified]
- Datadog tags it as `env:qa-infra`, and log `version` is the full git SHA. [verified]
- Slack: `#eng-qa-infra-ops` (`C08G790PSQY`) is for claims and pipeline announcements. `#build-qa-infra` (`C08FHJNN4DP`) gets GitHub Actions app-deploy posts, Buildkite infra failure posts, and manual-lock reminders (only where the pipeline has a Slack token). [verified]
- A deploy goes to every QA infra service. No option deploys just some services. [verified: `generate-qa-infra-deploy.sh` passes empty include/exclude bundles]

## 1. Prerequisites
What I actually used:
- **Buildkite**: a connector (MCP) authenticated as the human (Trevor), so builds show that person as creator and unblocker. It needs permission to create builds and unblock jobs on `VantaInc/qa-infra-deploy`, `qa-infra-infra-deploy-core` and `manually-lock-or-unlock-key`. Since Dec 13, the QA infra pipelines from the Slack thread are open to all of Eng (full access), and `manually-lock-or-unlock-key` is build-only (David Wasser, in the thread); Trevor's builds on both passed afterwards [verified]. `bk` CLI with an API token would also work [unverified]. The tools used were `create_build`, `list_jobs`, `unblock_job`, `get_build`, `list_builds`, `search_logs`, `read_logs` and `tail_logs`.
- **GitHub**: `gh` CLI (REST works with `repo` scope), used for PR head and status, check-run annotations, and the PR body. Note that `gh pr edit` failed because the token lacked `read:org`. I used the GitHub connector `update_pull_request` instead.
- **Slack**: read access to `#eng-qa-infra-ops`. The human posts the claim and done messages, or approves them.
- **Datadog**: log search and analytics with the `pup` CLI (team rule, Dec 14: prefer pup over the Datadog connector; `--no-agent`, read-only env `PUP_READ_ONLY=1 DD_READ_ONLY=1`).
- **Not needed**: VPN, local AWS credentials, or a local repo checkout. The box had no AWS CLI or creds, so `aws ecs describe-task-definition` was **not** available (see Gotchas).
- **Before deploying**: the commit must be pushed to the branch, and PR CI on it should be green (`gh api repos/VantaInc/obsidian/commits/<sha>/status`).

## 2. Pick and claim the environment
1. Read the recent messages in `#eng-qa-infra-ops`. A claim is a short top-level message, such as "taking app deploys", "taking apps", "taking infra deploys" or "taking app and infra deploys". It is **released** by a `:done:` (or `:white_check_mark:`) reaction on the claim, or sometimes a thread reply like "we are good, we verified".
2. An app-deploy claim with no reaction and no closing reply is **still held**. Cross-check it:
   - Datadog: `env:qa-infra service:web` shows which `version` (SHA) is running now.
   - Recent builds of `qa-infra-deploy`, and runs of GitHub Actions `core-platform-qa-infra-deploy.yml`, show who deployed what.
3. **Other people's claims, by age** (Trevor, Dec 9, replacing the Dec 7 "ask first" policy). Measure from the claim's post time (and their last deploy run) to now:
   - **More than a few hours old (3h or more):** it's stale, even with no ✅, unless the claim deliberately says they need it for an extended period (then ask in its thread). Take it without messaging the holder. Post your own claim as usual (step 5). Their workflow lock gets re-enabled at your release anyway.
   - **Within the last few hours (under 3h):** ask the holder in their claim's thread, as the human (Trevor allowed this, Dec 9; no extra ask), whether they're done (e.g. "Hey <name>, are you done with qa-infra app deploys? I'd like to take it for a validation deploy of <PR URL> when you're finished."). Wait for their answer or ✅ before claiming. If they don't answer, recheck once the claim passes 3h old.
   - **Their deploy is still running:** wait for it to finish, whatever the claim's age.
4. **Check claims right before posting.** Read the last ~48 hours of top-level messages in `#eng-qa-infra-ops`, plus any older claim still without a ✅/`:done:` reaction, and apply step 3 to each one held by someone else. Also check for anyone else's `qa-infra-deploy` build, GitHub Actions app deploy, or infra pipeline build that is running or finished recently, and date it. For infra deploys, run the lock check (2a). Re-check right before posting, even if you checked earlier. When you take over a stale claim, note in your report whose claim it was and how old.
5. Post the claim as the human, e.g. `taking app deploys`. App deploys and infra deploys are claimed separately. Record the message ts so you can add the ✅ to it at release. Example: Dec 7, ts `1796654585.623129`.


### 2a. Check the deploy lock (infra deploys)
Each Buildkite infra pipeline guards its Terraform state with a prod-lock key [verified in code and runs]:

| Pipeline | Lock key |
|---|---|
| `qa-infra-infra-deploy-core` | `qa-infra-infra-deploy-core` |
| `qa-infra-infra-deploy-crypto-service` | `qa-infra-infra-deploy-crypto-service` |
| `qa-infra-deploy-service-bundle` | `qa-infra-deploy-service-bundle` |

How it behaves:
- A manual apply build (`DEPLOY_ACTION=apply`) takes the key at its lock step (`lock-core` for core) and **keeps it after the build ends**, so you can test. Nothing releases it but `manually-lock-or-unlock-key` `unlock`.
- A `main` push build takes the key and releases it in its last step (`release-core-lock`), however the deploy ended.
- While the key is held, any other apply build, including main's infra CD, **waits at its lock step for up to 60 minutes, then fails**. Holding the key is what stops `main` from re-applying over your branch, and also what blocks everyone else.
- The lock step can't be retried by hand. If it failed, release the key (if it's yours to release) and start a new build.

**Check** (read-only): create a build of `manually-lock-or-unlock-key` on `main` (`create_build {org_slug: VantaInc, pipeline_slug: manually-lock-or-unlock-key, branch: main, commit: HEAD, message: "check <key> (<reason>)"}`), then `unblock_job` the `lock-input` step with `input_mode=check` and `input_lock_key=<key>`. The default key is `production-lock`; never leave it. Read the `:closed_lock_with_key: run` job log (`search_logs` pattern `locked`): it prints `{"locked":true,"holder":"https://buildkite.com/VantaInc/<pipeline>/builds/<n>"}` or `locked:false`. Open the holder build for its creator and time.

**If someone else holds it:**
- Holder build still running: wait for it.
- Holder build finished: treat it as that person's claim and apply the age rule in step 3 below (Trevor confirmed this for locks, Dec 14). Under 3h, ask them in their claim's thread first (Geet Kumar did exactly this with Trevor before unlocking, Dec 14). If a claim in `#eng-qa-infra-ops` deliberately says they need it for an extended period, it isn't stale at any age: ask in that thread. Otherwise, once stale, or they said go: `unlock` it, note whose build held it and how old it was, then take it with your own apply build.
- Never `unlock` a key whose holder you haven't identified. `unlock` frees it regardless of who holds it.

**Unlock** your own key: same pipeline, `input_mode=unlock`, same key. Run `check` first and confirm the holder is your build. Name the build message after what it releases, e.g. `unlock qa-infra-infra-deploy-core (held by our build 41, <reason>)`.
- Unlock when testing is done (section 6), or right after the apply if the test doesn't need main's CD kept off your infra.
- Unlock before re-applying from your own branch: your next apply build would otherwise wait on your own key. In practice: check → unlock → new apply build (Trevor's runs #90–#92, Dec 13).
- `lock` mode also exists (takes the key without a deploy). I haven't seen it used; don't use it without a reason the human agreed to [unverified].

## 3. Trigger the deploy (Buildkite `qa-infra-deploy`)
- Pipeline: https://buildkite.com/VantaInc/qa-infra-deploy ("Deploys a selected Git revision to QA Infra"). [verified]
  - The UI pipeline step runs `.buildkite/steps/upload-pipeline.sh`, which uploads `.buildkite/pipelines/core-platform/qa-infra-deploy.yml`.
  - That pipeline then runs `.buildkite/pipelines/core-platform/dynamic/generate-qa-infra-deploy.sh`.
- **Create the build** with `branch=<your branch>` and `commit=<full sha>`. The SHA must be on that branch; `resolve-git-sha-on-ref.sh` checks the last 1024 commits.
  - Connector call: `create_build {org_slug: VantaInc, pipeline_slug: qa-infra-deploy, branch, commit, message: "QA Infra deploy for PR #<n> (requested by <github-user>)"}`
  - CLI equivalent [unverified]: `bk build create -p qa-infra-deploy -b <branch> -c <sha> -m "QA Infra deploy for PR #<n>"`
- **Unblock the input step** `qa-infra-deploy-input` (":pencil2: Configure QA Infra deployment"). It shows as `blocked` about 1–3 minutes after creation, once the upload step has run. Find its job id with `list_jobs`, then call `unblock_job` with these fields:

| field key | value used | notes |
|---|---|---|
| `input_git_sha` | full SHA | default `${BUILDKITE_COMMIT}`; short SHAs are accepted |
| `input_build_and_push_images` | `true` | `true`/`false`. Use `true` for any code change, so images are built for the SHA |
| `input_max_parallel_builds` | empty | optional, matches `[1-9][0-9]*`, only used for image builds |
| `input_dry_run` | `false` | `true` builds no images, skips stabilization, library syncs and subgraph publish, and passes dry-run to the children |

  - The step is skipped only when the build is started by another build's trigger step. An API-created build still blocks. [verified]
- **The app deploy takes no lock.** `verify-deployment-lock.sh` returns early for any environment that isn't prod. [verified] Only the infra pipelines lock (2a).

## 4. What runs, and how to watch it
In order (#54 took about 70 minutes in total, 6:46 to 7:56 AM PT):
1. `:docker: Build and tag Docker images`: triggers `docker-build-tag-all`, about 30 minutes (#460).
2. `:mongodb: Create MongoDB indexes`: triggers `mongo-index-batch-deploy`, about 6 minutes (#47).
3. `:rocket: Deploy backend services`: triggers `deploy-backend-services`, about 7 minutes (#339).
   - It has these jobs: `Deploy ECS services (us-east-1)` (`.buildkite/scripts/developer-experience/deploy-ecs-services.sh`, which runs `scripts/deployments/deploy_ecs_services.sh` as role `qa-infra-deploy-oidc`), Lambdas, and Batch jobs.
   - A `:no_entry: Reject direct dispatch` job shows as "broken" (`conditional_failed`). That is normal.
4. `:satellite: Publish QA Infra Apollo subgraphs (non-blocking)` (soft fail).
5. `:rocket: Deploy Oso policy`: triggers `batch-job-submit`.
6. `:cloudflare: Deploy Trust CNAME` (`deploy-trust-cname`) and `:cloudflare: Deploy web client` (`deploy-web-client`, about 10 minutes).
7. `:hourglass_flowing_sand: Wait for service stabilization (us-east-1)`: `.buildkite/scripts/developer-experience/wait-for-service-stabilization.sh`, 40-minute timeout.
8. `:books: Trigger library syncs` (soft fail): see Gotchas.
9. `:mongodb: Clean MongoDB indexes`.

Watching:
- Poll `list_jobs` on the parent every 3–5 minutes; with no failures, nothing needs doing. To find child builds, run `list_builds {branch: <branch>, created_from: <deploy start>}` across all pipelines.
- For a failure, call `list_jobs {state: "failed,timed_out,expired"}` on the child, then `tail_logs` / `search_logs` on the job.
- **Task-definition revisions**: in the `deploy-backend-services` ECS job, run `search_logs` with pattern `task-definition/web(-admin)?:`. Lines look like `[web] Successfully registered task definition. { taskDefinitionArn: 'arn:aws:ecs:us-east-1:443370698712:task-definition/web:3472' ... }`. In #54, `web:3472` and `web-admin:3444` were registered at 7:24 AM PT. The log does **not** print the task-definition contents.
- **Stabilization**: `search_logs` pattern `is stable|still waiting|Finished waiting`. Example: `Service web is stable (waited for 0.2 seconds)`. One slow service can hold the step for many minutes. In #54 `post-fetch-consumer` took 877s, against 46s before, and still passed.

## 5. Verify
Use the time window from the ECS registration time to now (Datadog, `env:qa-infra`):
- **Rollout**: `env:qa-infra service:(web OR web-admin)`, grouped by `version`. The new SHA should take over and the old SHA should stop.
- **Errors**: `env:qa-infra service:(web OR web-admin) status:error`. The baseline is 0 per 24 hours.
- **Secret / startup errors**: `env:qa-infra -service:resource-fetcher ("ResourceInitializationError" OR "unable to pull secrets" OR "ParameterNotFound" OR "ssm:GetParameters")`. Exclude `resource-fetcher`, which constantly logs an unrelated kms:Decrypt AccessDenied. ECS task-start failures show up as ECS events, not app logs [unverified]. In practice the signal is the stabilization step failing, or the service's new version never logging.
- **App-level config load**: `Fetching config parameters from SSM.` / `Fetched all SSM parameters.` appear on startup of each service.
- **Apollo specifically**: `env:qa-infra service:(web OR web-admin) ("Apollo usage reporting starting" OR "appears to be a subgraph")`.
  - Each new task logs the subgraph warning, tagged `version:<sha>`.
  - A few seconds later it logs one `Apollo usage reporting starting! See your graph at https://studio.apollographql.com/graph/web-vanta@qa-infra/` and one for `llama-manada@qa-infra`.
  - The startup lines have no version tag, so match them to the warning by time.
- Put the evidence (build URLs, task-def revisions, timestamps in PT, queries and Datadog links) in the PR description if it's asked for.

## 6. Release the environment / roll back
- **Release** (Trevor, Dec 9). When testing is done (and QA infra is back on `main` if that was part of the job):
  1. **Unlock every infra key your builds hold** (2a): `check`, confirm the holder is your build, then `unlock`. Main's infra CD resumes on the next push.
  2. **Re-enable the app workflow:** `gh workflow enable core-platform-qa-infra-deploy.yml -R VantaInc/obsidian`, so main app CD resumes, then confirm with `gh api repos/VantaInc/obsidian/actions/workflows/core-platform-qa-infra-deploy.yml -q .state` that it's `active`.
  3. **Add a ✅ (`white_check_mark`) reaction to your own claim message.** Don't post a done note or thread reply.
- **Roll back / reset** [unverified]: QA infra does not reset itself after a branch deploy. Options:
  - Deploy the latest `main` SHA through `qa-infra-deploy` (branch `main`).
  - Re-enable the GitHub Actions app workflow so main CD resumes (part of release).
  - By convention, the next claimant just deploys over it.

## 7. Buildkite vs GitHub Actions
- GitHub Actions app deploy still exists: **"QA-Infra Application Deploy"**, `.github/workflows/core-platform-qa-infra-deploy.yml`, `workflow_dispatch` with inputs `actor`, `build-and-push` (bool) and `fetch-depth-override`, `concurrency: terraform-qa-infra`. [verified]
  - Main QA CD runs through it as `developer-experience-ci-cd-app[bot]`. It posts to `#build-qa-infra`.
  - With `build-and-push`, its `disable-qa-infra-deploy` job **disables the workflow itself** and posts a "please re-enable" reminder, so main can't overwrite a branch deploy. It was `disabled_manually` on Dec 14 (updated 8:42 AM PT).
  - **Do not enable it** during a branch test or teardown; re-enable it only at release.
- Buildkite `qa-infra-deploy` (app): **no** Slack post, **no** disabling of the GitHub Actions workflow [verified from `generate-qa-infra-deploy.sh`]. Check the workflow's state first; if it's enabled, a `main` push could deploy over your branch [unverified timing].
- Infra (Terraform) is **Buildkite only** now for core, crypto-service and service bundles. Their GitHub Actions workflows are gone (core: https://github.com/VantaInc/obsidian/pull/250756; crypto-service: https://github.com/VantaInc/obsidian/pull/249790; service bundles replaced `service-bundle-qa-infra-infra-deploy.yml`). The deploy lock (2a) replaces disabling a GitHub Actions workflow.

## 8. Gotchas
- **No Slack start/result posts for core infra.** Buildkite's Slack integration posts to `#build-qa-infra` only when the pre or an apply step fails. Watch the build yourself. [verified in the pipeline doc]
- **Terraform versions can differ**: the apply steps use the CI base image's Terraform; PR plans pin a version. Check that they agree before applying (pipeline doc's known gap).
- **Secrets must exist first.** If a change makes ECS resolve new SSM params (task-def `secrets`), create them before deploying. Otherwise tasks fail to start [unverified failure mode]. For Apollo (#240562): `masterconfig.auth.apollo.key_new` and `supergraph_key`, under KMS `alias/config-key`. Trevor created them himself before #54.
- **Library syncs always fail on Buildkite QA deploys** [verified]. `trigger-library-syncs.sh` dispatches `sync-{control,document,policy}-library-qa-infra.yml` and `sync-variant-mappings-qa-infra.yml` on a tag `qa-infra-deployed-<sha>`.
  - Their `*-internal.yml` use the turbo cache `main` for every environment except staging. `run-setup-turbo-cache` then assumes `turborepo-cache-main-oidc` (account 891377194718).
  - Its trust policy (`infra/build/main.tf`, `module "main-cache"`) doesn't allow `refs/tags/qa-infra-deployed-*`, so it fails with `Could not assume role with OIDC: Not authorized to perform sts:AssumeRoleWithWebIdentity` in "Setup Vanta monorepo".
  - The step is soft-fail, but it puts 4 red checks on the PR. It isn't caused by the PR. Core Platform / DX own the fix (choose `dev` cache except in prod).
  - Examples: runs on Dec 4 (`cc86605`) and Dec 7 (`b852932`).
- **No direct task-definition inspection without AWS creds.** Proving `secrets` vs `environment` needs `aws ecs describe-task-definition --task-definition web:<rev> --region us-east-1` with QA infra credentials (account 443370698712). Not available on the box.
- **GitHub Actions job logs** download from `*.blob.core.windows.net`, which may be blocked by the bot network allowlist. Use check-run annotations instead: `gh api repos/VantaInc/obsidian/check-runs/<job_id>/annotations`.
- **Editing the PR body** causes a new PR event, so `buildkite/security-risk-labels` runs again. That's harmless.
- **Expect about 60–70 minutes.** Don't poll in tight loops.
- **Read a failure before retrying.** Report the failing job's actual error text first; never rerun blind.
- **Branch moves during a deploy are safe.** The deploy is pinned to the SHA you unblocked with, and syncs use the deployed-SHA tag.

## 9. First-time service: a new ECS service in QA infra
Researched in the repo Dec 7; infra steps moved to Buildkite Dec 11. Steps not read from a file or seen in a run are marked [unverified].

### (a) ECR repo: Terraform creates it, from `services.yml` [verified in code]
- `infra/ecr/locals.tf` reads `../../services.yml`; `infra/ecr/ecr.tf` (`module "standard_repo"`) creates one repo per service that has a `docker_image_name` not starting with `lambda` and non-empty `team`, `workload` and `business-unit`. Without these, no repo is created and the image push fails [unverified failure mode].
- QA infra has `use_independent_ecr: true` (`.github/infra-matrix-qa-infra.yml`), so the core pipeline's `plan-ecr-us-east-1`/`apply-ecr-us-east-1` steps create the repo. Don't create it by hand; the infra apply must run **before** the image build.

### (b) `qa-infra-infra-deploy-core` [verified in code and runs]
- Every build plans `aws`, `ecr` and `cloudflare`. It applies only for UI/API builds with build env `DEPLOY_ACTION=apply`, from **any branch** (apply guard in `.buildkite/pipelines/core-platform/qa-infra-infra-deploy-core.md`).
  - Plan: `create_build {org_slug: VantaInc, pipeline_slug: qa-infra-infra-deploy-core, branch, commit, message}`.
  - Apply: the same with `environment: [{key: DEPLOY_ACTION, value: apply}]`. CLI form [unverified]: `bk build create -p qa-infra-infra-deploy-core -b <branch> -c <sha> -e DEPLOY_ACTION=apply`.
  - Trevor's spike ran plan then apply builds this way, about 10 minutes apart (#44 → #45, Dec 13).
- Order inside an apply: `lock-core` (takes the key, 2a) → `pre-core` (records GitHub Deployment `qa-infra-infra-aws`, runs `assert_moving_forward.sh`) → `apply-aws-us-east-1` and `apply-ecr-us-east-1` → `apply-cloudflare-us-east-1` (after aws) → `post-core`. A manual build has no release step.
- `assert_moving_forward.sh <candidate> <last_deployed> qa-infra <branch>`: skipped on `main`; candidate must be `ahead`/`identical` vs the last `qa-infra-infra-aws` deployment, else "rebase your branch to include <last_sha>, or deploy main branch first". No skip flag; merge `main` in (merge commit, no force-push) shortly before applying.
- Apply steps time out after 70 (aws), 30 (ecr) and 20 (cloudflare) minutes and allow no manual retry. Start a new build (and unlock your own key first, 2a).

### (c) Main CD and your branch's infra [verified in code]
- A push to `main` that changes infra paths applies main's Terraform (assert_moving_forward is skipped on main), which would undo your branch's infra. While your key is held, those push builds wait at the lock, then fail after an hour; the next push after you unlock deploys main's changes (its pre step compares against the deployed commit).
- So hold the key for the test window and unlock promptly; a long hold makes main's infra builds fail for everyone.
- Unresolved: the Buildkite API reports `qa-infra-infra-deploy-core` trigger mode `none`, while its doc says pushes to `main` build. Nobody has confirmed which is true (Trevor doesn't know either, Dec 14), so assume main's CD can run and keep the key held during your test window.

### (d) Order of steps [order inferred from these dependencies]
1. Claim in `#eng-qa-infra-ops` for **app and infra** deploys.
2. Pre-check: lock `check` on `qa-infra-infra-deploy-core` (2a); any SSM params the new service reads exist in QA infra (443370698712, us-east-1).
3. Merge latest `main` into the branch and push. Confirm it's `ahead` of the last deployment: `gh api 'repos/VantaInc/obsidian/deployments?environment=qa-infra-infra-aws&per_page=1'`, then `gh api repos/VantaInc/obsidian/compare/<last>...<new_head> -q .status`. Wait for PR CI.
4. Plan build (no `DEPLOY_ACTION`). Review `plan-aws`/`plan-ecr` for the new service's resources only.
5. Apply build with `DEPLOY_ACTION=apply`. Your build now holds the key.
6. App deploy of the same SHA via Buildkite `qa-infra-deploy` (sections 3–4).
7. Verify (section 5): the new service in the stabilization log, Datadog `env:qa-infra service:<new-service>` on `version:<sha>`. Expect the library-sync red checks.
8. Release (section 6). Once main's CD runs again, it restores main's apps, but main's infra apply **cannot** remove the new ECS service (`prevent_destroy = true` on `aws_ecs_service`; the apply fails instead) [verified Dec 7]. Tear down with section 10.

### (e) Notes from earlier runs
- Dec 7 (feature-flagging, PR #241727): Buildkite refused `qa-infra-infra-deploy-core` to non-core-platform users then, so the GitHub Actions workflow was used. Both have changed: access is open to Eng (Dec 13) and the workflow is deleted. A new service planned as 13 to add, 0 to destroy, plus small unrelated drift.
- Dec 13 (Router RFC spike): one apply raced a listener-rule priority and failed; a fresh apply build after check → unlock passed (#40 → #41).
- To see gateway query plans in qa-infra, the branch exposed them with `exposeQueryPlans: Config.isDev || Config.isQaInfra`.

## 10. Tear down a test service and return QA infra to `main`
Verified Dec 7 with the old GitHub Actions infra workflow; the Buildkite version of steps 3–6 below follows the pipeline docs and hasn't been run end to end [unverified].
Why this is needed: `main`'s Terraform can't delete the branch's ECS service (`prevent_destroy = true` on the four `aws_ecs_service` blocks in `infra/aws/fargate/fargate.tf`), and if the branch was the last infra deploy, `assert_moving_forward` refuses a plain branch off `main`.

1. **App deploy of `main`** through Buildkite `qa-infra-deploy` (branch `main`, `input_git_sha` = full main HEAD SHA, `input_build_and_push_images=true`, `input_dry_run=false`). This moves callers off the test service. About 60 minutes; step 2 can run alongside it.
2. **Throwaway teardown branch** off `main` with ONE commit (human as author, Grokbot co-author trailer) setting `prevent_destroy = false` on all four `aws_ecs_service` blocks. Make it pass `assert_moving_forward`:
   - Last deployment: `gh api 'repos/VantaInc/obsidian/deployments?environment=qa-infra-infra-aws&per_page=1'`.
   - If `compare/<last>...main` is `diverged`, build the commit with tree = main + the one-file change and parents `[main HEAD, last deployed SHA]` (`git commit-tree` or the GitHub git-data API).
   - Check `compare/<last>...<new>` is `ahead` and `compare/main...<new>` touches only `fargate.tf`. Normal push only.
3. **Plan before applying:** a `qa-infra-infra-deploy-core` build of the throwaway branch with no `DEPLOY_ACTION`. Search the `plan-aws-us-east-1` log for `will be destroyed`, `must be replaced` and `Plan:`. **Stop** if anything outside the test service would be destroyed or replaced. Expected for one service: about 13 destroys, 0 adds, plus known drift. The ECR repo is removed by the ecr project (`force_delete = true`).
4. **Apply:** lock `check` (2a), unlock your own stale key if needed, then an apply build of the throwaway branch (`DEPLOY_ACTION=apply`). Confirm success, then that the service's tasks stopped (Datadog `env:qa-infra service:<svc>`, `aws.ecs.service.running{servicename:<svc>}` stops reporting).
5. **Clean up:** delete the throwaway branch; `check` then `unlock` the key your apply build holds.
6. **Infra deploy from `main`:** after the main app deploy's `deploy-backend-services` has passed, an apply build of `qa-infra-infra-deploy-core` on `main` (assert_moving_forward is skipped on main), then unlock its key. It should have almost nothing to change and become the latest `qa-infra-infra-aws` deployment.
7. **Finish:** release (section 6).

Dec 7 run (GitHub Actions era): app #57 on `7277d8b9`; teardown run 47957631108 (13 destroyed); main infra run 47963949502 on `69e7e648`.

## 11. Collecting evidence in the qa-infra app
- **Login:** `app.qa.infra.vanta.com` uses an emailed magic link. Request it for a shared test account; the email shows up in Slack `#qa-infra-login-link` as a Slackbot email file. Read it with the Slack connector (read channel, then read file), unescape `\/`, and take the `https://app.qa.infra.vanta.com/login/verify?code=…` URL. Single-use, expires in 30 minutes. Never paste it in chat.
- **Ad-hoc GraphQL is blocked:** unsigned POSTs to `/graphql` get Cloudflare 403 "Access denied!", because the app only sends signed queries. The browser's own requests go to `/c/<org>/graphql?operation=…`; capture those in the network panel instead.
- **GraphiQL doesn't work from a machine off Tailscale:** `/graphiql` returns 200 but renders blank, and `/c/<org>/graphiql` is "Page not found". Ask the human to grab GraphiQL screenshots from their own Tailscale-connected machine, or use Datadog APM traces (search spans for the subgraph's `POST /graphql`) as proof of routing.
- **Datadog:** use `pup` (spans, traces, metrics, logs). The box browser's Datadog SSO goes to Okta Verify enrollment; don't use it.
