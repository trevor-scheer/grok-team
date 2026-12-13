---
name: qa-infra-deploy
description: >-
  Use when a VantaInc/obsidian branch or PR needs a manual deploy to QA infra
  (app deploy, infra/Terraform deploy, or both for a new service), or when a
  test service must be torn down and QA infra returned to main: choosing which
  deploy, claiming, triggering, watching, verifying, collecting evidence,
  tearing down, releasing.
---
# Deploy a VantaInc/obsidian branch to QA infra

QA infra is a test run, never the target. Code and config in the PR must work for every deployment environment; nothing in it may be QA-infra-only.

## Which deploy do you need? (decide first)
- **App deploy only** (Buildkite `qa-infra-deploy`, sections 3–5): the branch changes only app code, images or task env for services that already exist in QA infra.
- **Infra deploy, then app deploy** (GitHub Actions `core-platform-qa-infra-infra-deploy-core.yml` dispatch, or Buildkite `qa-infra-infra-deploy-core` with `DEPLOY_ACTION=apply` if you're on core-platform; then `qa-infra-deploy`; section 9): the branch touches `infra/**` or `services.yml`, e.g. a new service, a new ECR repo, IAM, KMS, target groups or SSM parameters. Infra goes first, then the app deploy of the same SHA.
- When unsure, diff the branch against `main` for `infra/**` and `services.yml`; any change there means infra first.
- Claim what you'll run in `#eng-qa-infra-ops`: "taking app deploys", or "taking app and infra deploys". Pausing the QA infra Terraform workflow during the test is assumed by an infra claim and needs no separate announcement (Trevor, Dec 7).
- **Tearing a test service back down** is its own flow: section 10. Plan for it before you deploy a new service, because `main` cannot remove it.

## Human gates
The human (Trevor) owns the claim and done messages in Slack, taking over stale claims, disabling or re-enabling shared CD workflows, and whether to resume app CD afterwards. Prepare these and ask through the attention queue; never post to Slack or toggle shared workflows on your own.

## Before an infra apply from a branch
`assert_moving_forward.sh` blocks branches that are behind or diverged from the last `qa-infra-infra-aws` deployment, with no skip flag. Merge latest `main` into the branch (plain merge, never force-push) right before applying, and re-merge if another `main` infra deploy lands first. The lock key for `manually-lock-or-unlock-key` is `qa-infra-infra-deploy-core` (not the production default); run `check` before `unlock`.

---

Based on `qa-infra-deploy` #54 (PR #240562, `b852932`, Dec 7 2026) and the repo files named below.
Labels: **[verified]** = read in the repo or seen in a real run; **[unverified]** = inferred, not tested.

## 0. Facts about the environment
- QA infra is a single AWS account, `443370698712`, in one region, `us-east-1`. Its ECS cluster is `main-cluster`, and other clusters such as `hello-world-cluster` and `sandbox-cluster` are also stabilized. [verified]
- Datadog tags it as `env:qa-infra`, and log `version` is the full git SHA. [verified]
- Slack: `#eng-qa-infra-ops` (`C08G790PSQY`) is for claims. `#build-qa-infra` (`C08FHJNN4DP`) is where the GitHub Actions deploy posts. [verified]
- A deploy goes to every QA infra service. No option deploys just some services. [verified: `generate-qa-infra-deploy.sh` passes empty include/exclude bundles]

## 1. Prerequisites
What I actually used:
- **Buildkite**: a connector (MCP) authenticated as the human (Trevor), so builds show that person as creator and unblocker. It needs permission to create builds and unblock jobs on `VantaInc/qa-infra-deploy`. `bk` CLI with an API token would also work [unverified]. The tools used were `create_build`, `list_jobs`, `unblock_job`, `get_build`, `list_builds`, `search_logs`, `read_logs` and `tail_logs`.
- **GitHub**: `gh` CLI (REST works with `repo` scope), used for PR head and status, check-run annotations, and the PR body. Note that `gh pr edit` failed because the token lacked `read:org`. I used the GitHub connector `update_pull_request` instead.
- **Slack**: read access to `#eng-qa-infra-ops`. The human posts the claim and done messages, or approves them.
- **Datadog**: log search and analytics (MCP `search_datadog_logs` / `analyze_datadog_logs`).
- **Not needed**: VPN, local AWS credentials, or a local repo checkout. The box had no AWS CLI or creds, so `aws ecs describe-task-definition` was **not** available (see Gotchas).
- **Before deploying**: the commit must be pushed to the branch, and PR CI on it should be green (`gh api repos/VantaInc/obsidian/commits/<sha>/status`).

## 2. Pick and claim the environment
1. Read the recent messages in `#eng-qa-infra-ops`. A claim is a short top-level message, such as "taking app deploys", "taking apps", "taking infra deploys" or "taking app and infra deploys". It is **released** by a `:done:` (or `:white_check_mark:`) reaction on the claim, or sometimes a thread reply like "we are good, we verified".
2. An app-deploy claim with no reaction and no closing reply is **still held**. Cross-check it:
   - Datadog: `env:qa-infra service:web` shows which `version` (SHA) is running now.
   - Recent builds of `qa-infra-deploy`, and runs of GitHub Actions `core-platform-qa-infra-deploy.yml`, show who deployed what.
3. **Stale claims**: on Dec 7, Trevor's policy was "nobody's allowed to hold it that long". He took over a 3-day-old claim. Whether to take over is the human's call. Previous holders sometimes hand over in the thread.
4. Post the claim as the human, e.g. `taking app deploys`. App deploys and infra deploys are claimed separately. Record the message ts so the done note can go in its thread. Example: Dec 7, ts `1796654585.623129`.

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
- **QA infra has no deploy lock.** `verify-deployment-lock.sh` returns early for any environment that isn't prod. [verified]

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
- **Release** [verified convention]: post a done note in the claim's thread (e.g. "done, thanks! #<pr> validated in qa-infra") and/or add `:done:` to the claim.
- **Roll back / reset** [unverified]: QA infra does not reset itself after a branch deploy. Options:
  - Deploy the latest `main` SHA through `qa-infra-deploy` (branch `main`).
  - Re-enable GitHub Actions `core-platform-qa-infra-deploy.yml` so main CD resumes. Re-enabling is the human's call. Other people's branch deploys may have disabled it on purpose.
  - By convention, the next claimant just deploys over it.

## 7. Buildkite vs GitHub Actions
- GitHub Actions: **"QA-Infra Application Deploy"**, `.github/workflows/core-platform-qa-infra-deploy.yml`, `workflow_dispatch` with inputs `actor`, `build-and-push` (bool) and `fetch-depth-override`. It uses `concurrency: terraform-qa-infra`. [verified]
  - Main QA CD runs through it as `developer-experience-ci-cd-app[bot]`.
  - **Do not enable it** as part of a branch test or teardown; leave its state alone.
  - It posts start and finish messages to `#build-qa-infra` (`C08FHJNN4DP`).
  - When `build-and-push` is set, its `disable-qa-infra-deploy` job **disables the workflow itself** (`gh api .../workflows/<file>/disable`) and posts a "please re-enable" reminder to `#build-qa-infra`, so main can't overwrite a branch deploy.
  - On Dec 7 it was `disabled_manually`, left that way by an earlier branch deploy (updated Dec 5, 5:27 PM PT).
- Buildkite `qa-infra-deploy`: has **no** Slack post and **no** disabling of the GitHub Actions workflow [verified from `generate-qa-infra-deploy.sh`]. Check the workflow's state first; if it's enabled, a `main` push could deploy over your branch [unverified timing].
- Do not confuse these with `qa-infra-deploy-service-bundle` / `qa-infra-infra-deploy-*`, which are Terraform/infra pipelines with their own `prod-lock` key.

## 8. Gotchas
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
Researched in the repo on Dec 7, around 11:15 AM PT. I have **not** run this path; any step not read from a file is marked [unverified].

### (a) ECR repo: Terraform creates it, from `services.yml` [verified in code]
- `infra/ecr/locals.tf` reads `../../services.yml`.
- `infra/ecr/ecr.tf` (`module "standard_repo"`, `for_each = local.standard_services_info`) creates one repo per service. A service qualifies only when it has:
  - a `docker_image_name` that does **not** start with `lambda`,
  - non-empty `team`, `workload` and `business-unit` fields.
  - Without these, no repo is created and the image push fails [unverified failure mode].
- QA infra's row in `.github/infra-matrix-qa-infra.yml` has `use_independent_ecr: true`, so the `ecr` Terraform project is applied for QA infra. That project is `apply-ecr-us-east-1` in Buildkite and the `ecr` job (role `ecr-deploy-oidc`) in GitHub Actions.
- So you **don't create the repo by hand**. The infra apply creates it, and it must run **before** the image build and push.
- The GitHub Actions push trigger skips changes limited to `infra/ecr/**`, but it does fire on `services.yml`.

### (b) `qa-infra-infra-deploy-core` with `DEPLOY_ACTION=apply` from a branch [verified in code]
- It applies only for UI/API builds with build env `DEPLOY_ACTION=apply`, from **any branch** (`.buildkite/pipelines/core-platform/qa-infra-infra-deploy-core.md`, apply guard).
  - Example: `bk build create -p qa-infra-infra-deploy-core -b <branch> -c <sha> -e DEPLOY_ACTION=apply` [CLI form unverified].
  - Via the connector: `create_build` with `environment: [{key: DEPLOY_ACTION, value: apply}]`.
  - Any other value plans only, which is a good dry run.
- `pre-core` runs `scripts/deployments/assert_moving_forward.sh <candidate> <last_deployed> qa-infra <branch>`:
  - On `main` the check is skipped.
  - With no previous deployment, it allows the deploy.
  - Otherwise the candidate must be `ahead`/`identical` compared with the last deployed SHA of the GitHub Deployment `qa-infra-infra-aws`. `behind`/`diverged` fails with "rebase your branch to include <last_sha>, or deploy main branch first".
- **There is no flag to skip it.** The way past is to make the candidate a descendant of the last deployed infra SHA. Merge latest `main` into the branch (a normal merge commit, no force-push) right before applying, or deploy `main` first.
- **Live check, Dec 7 ~11:15 AM PT:**
  - The last `qa-infra-infra-aws` deployment was `4780797245` at 11:10 AM PT, from main CD.
  - Main CD applies QA infra on most `main` pushes, so the last deployed SHA keeps moving. Merge `main` in shortly before you apply. If a main infra deploy lands in between, merge again.
- Apply steps time out after 70 minutes (aws), 30 (ecr) and 20 (cloudflare) and can't be retried by hand. Start a new build instead.

### (c) Deploy lock [verified in code]
- `lock-core` takes the prod-lock key **`qa-infra-infra-deploy-core`**. The key **outlives the build**, so the deployer can test, and a reminder goes to `#build-qa-infra` (C08FHJNN4DP).
- If someone else already holds the key, `lock-core` fails, with no manual retry. Release the key, then start a new build.
- To release, use the Buildkite pipeline **`manually-lock-or-unlock-key`** (https://buildkite.com/VantaInc/manually-lock-or-unlock-key, `.buildkite/pipelines/developer-experience/manually-lock-or-unlock-key.yml`).
  - Create a build on `main` and unblock the `lock-input` step with `input_mode` = `check` | `lock` | `unlock` and `input_lock_key` = `qa-infra-infra-deploy-core` (the default is `production-lock`, which is wrong here).
  - `unlock` releases the key no matter who holds it. Run `check` first.
- When to unlock: after you've finished testing and are releasing the environment. Releasing it straight after the apply is fine if nobody else needs to be blocked [unverified convention].
- **Gotcha [inferred from the docs]:** GitHub Actions `core-platform-qa-infra-infra-deploy-core.yml` does **not** honor this lock. Its file has no prod-lock step; the doc says "Apply only while the workflow above is idle, because both share the Terraform state".

### (d) The workflows involved [verified in code]
| What | Where | Triggers | Notes |
|---|---|---|---|
| Infra (Terraform aws/ecr/cloudflare) | GitHub Actions `.github/workflows/core-platform-qa-infra-infra-deploy-core.yml` ("QA-Infra Infra Deploy - Core") → `core-platform-internal-infra-deploy-core.yml` | `push` to `main` on `services.yml`, `infra/**` (excluding `infra/ecr/**`, `infra/datadog/**`, `infra/incident-io/**`) and some workflow files; also `workflow_dispatch` | The system of record until the Buildkite cutover. A **manual** dispatch also runs `disable-qa-infra-deploy`, which disables **this infra workflow** itself. It was `active` on Dec 7. |
| Infra (Terraform) | Buildkite `qa-infra-infra-deploy-core` | manual only (trigger mode `none`) | Takes the `qa-infra-infra-deploy-core` lock. Does not disable either GitHub Actions workflow. |
| App deploy | GitHub Actions `.github/workflows/core-platform-qa-infra-deploy.yml` ("QA-Infra Application Deploy") | `workflow_dispatch` only; main CD dispatches it as `developer-experience-ci-cd-app[bot]` | With `build-and-push`, disables **itself**. It was `disabled_manually` on Dec 7, and GitHub won't run a disabled workflow, so dispatching it fails until it's enabled again. |
| App deploy | Buildkite `qa-infra-deploy` | manual | Sections 3–4. Doesn't disable anything and doesn't post to Slack. |

- `gh workflow enable <file> -R VantaInc/obsidian` re-enables only the workflow file you name.
  - `core-platform-qa-infra-deploy.yml` turns **app** CD from `main` back on. The next `main` app deploy will replace your branch's app images.
  - `core-platform-qa-infra-infra-deploy-core.yml` is only needed if a manual GitHub Actions infra run disabled it.
- **Risk [inferred]:** while the branch's infra is applied, a `main` push touching `infra/**`/`services.yml` runs the active GitHub Actions infra workflow, applies `main`'s Terraform, and may remove the new service's resources (main skips assert_moving_forward).
  - The GitHub Actions manual-dispatch path avoids this by disabling the infra workflow; the Buildkite path doesn't.
  - Options: run `gh workflow disable core-platform-qa-infra-infra-deploy-core.yml` for the test window and re-enable it afterwards, or accept the reset.
  - Either is the human's call. Disabling it pauses QA infra Terraform CD for everyone, so announce it in `#eng-qa-infra-ops`.

### (e) Order of steps [order is inferred from these dependencies; untested]
1. Claim in `#eng-qa-infra-ops` for **app and infra** deploys, e.g. "taking app and infra deploys".
2. Pre-check:
   - The GitHub Actions infra workflow is idle: `gh run list -R VantaInc/obsidian -w core-platform-qa-infra-infra-deploy-core.yml -L 3`.
   - Lock state: `manually-lock-or-unlock-key`, mode `check`, key `qa-infra-infra-deploy-core`.
   - Any SSM params the new service reads exist in QA infra (443370698712, us-east-1).
3. Merge latest `main` into the branch and push. Confirm the result is `ahead` of the last `qa-infra-infra-aws` deployment: `gh api repos/VantaInc/obsidian/deployments?environment=qa-infra-infra-aws&per_page=1`, then `gh api repos/VantaInc/obsidian/compare/<last>...<new_head> -q .status`. Wait for PR CI.
4. Optionally, guard against a main reset (see the risk above): `gh workflow disable core-platform-qa-infra-infra-deploy-core.yml`.
5. Optionally, plan: a `qa-infra-infra-deploy-core` build with no `DEPLOY_ACTION`. Review the `plan-aws`/`plan-ecr` output for the new service's ECR repo and ECS resources only.
6. Apply: a `qa-infra-infra-deploy-core` build on the branch with `DEPLOY_ACTION=apply`. This creates the ECR repo and the ECS service and related resources.
7. App deploy of the same SHA:
   - The Buildkite route (sections 3–4) works even while the GitHub Actions app workflow is disabled.
   - The GitHub Actions route needs `gh workflow enable core-platform-qa-infra-deploy.yml` first; then `gh workflow run core-platform-qa-infra-deploy.yml -R VantaInc/obsidian --ref <branch> -f build-and-push=true`. It disables itself again on start.
8. Verify (section 5): the new service in the stabilization log, with Datadog `env:qa-infra service:<new-service>` on `version:<sha>`. Expect the library-sync red checks (Gotchas).
9. Release:
   - unlock `qa-infra-infra-deploy-core` via `manually-lock-or-unlock-key`;
   - re-enable whichever workflows you disabled (`gh workflow enable …`; it's the human's call whether app CD should resume now);
   - post the done note or `:done:` on the claim.
   - Once re-enabled, `main` app CD restores `main`'s apps, but `main`'s infra apply **cannot** remove the new ECS service: `aws_ecs_service` has `prevent_destroy = true`, so the apply fails instead [verified Dec 7]. Tear down with section 10.

### (f) What actually worked, Dec 7 (feature-flagging, PR #241727) [verified]
- Buildkite `qa-infra-infra-deploy-core` refused the build: only the core-platform team may run it. The GitHub Actions route worked: `gh workflow enable core-platform-qa-infra-infra-deploy-core.yml -R VantaInc/obsidian`, then `gh workflow run core-platform-qa-infra-infra-deploy-core.yml -R VantaInc/obsidian --ref <branch>`. The run disables the workflow again within about a minute.
- The first `aws` apply failed and a `gh run rerun` ghost-queued (still "queued" hours later). A **fresh dispatch** passed. Never `gh run rerun` this workflow.
- The plan for a new service was 13 to add, 0 to destroy, plus a couple of unrelated in-place drift changes.
- To see gateway query plans in qa-infra, the branch exposed them with `exposeQueryPlans: Config.isDev || Config.isQaInfra`.

## 10. Tear down a test service and return QA infra to `main` [verified Dec 7, feature-flagging]
Why this is needed: `main`'s Terraform can't delete the branch's ECS service (`prevent_destroy = true` on the four `aws_ecs_service` blocks in `infra/aws/fargate/fargate.tf`), and if the branch was the last infra deploy, `assert_moving_forward` refuses a plain branch off `main`.

1. **App deploy of `main`** through Buildkite `qa-infra-deploy` (branch `main`, `input_git_sha` = full main HEAD SHA, `input_build_and_push_images=true`, `input_dry_run=false`). This moves web and other callers off the test service. About 60 minutes; step 2 can run alongside it.
2. **Throwaway teardown branch** off `main` with ONE commit (human as author, Grokbot co-author trailer) setting `prevent_destroy = false` on all four `aws_ecs_service` blocks. Make it pass `assert_moving_forward`:
   - Find the last deployment: `gh api 'repos/VantaInc/obsidian/deployments?environment=qa-infra-infra-aws&per_page=1'`.
   - If `compare/<last>...main` is `diverged`, build the commit with tree = main + the one-file change and parents `[main HEAD, last deployed SHA]` (`git commit-tree` or the GitHub git-data API). It brings none of the old branch's code.
   - Check `compare/<last>...<new>` is `ahead` and `compare/main...<new>` touches only `fargate.tf`. Normal push only.
3. **Get the plan before applying.** The GitHub Actions workflow applies with no plan mode. Open a **draft** PR from the throwaway branch only to get PR CI's "AWS Plan (qa-infra, us-east-1)" job (make sure you read the qa-infra job, not staging). Search its log for `will be destroyed`, `must be replaced` and `Plan:`. **Stop** if anything outside the test service would be destroyed or replaced. Expected for one service: about 13 destroys (service, task def, target group, listener rule, route53 record, IAM role/policy/attachments, s2s verify policy + attachment, log group, data protection policy, subscription filter), 0 adds, plus known drift.
   - The ECR repo isn't in the AWS plan; the `ecr` project deletes it (`force_delete = true`, so images don't block it).
4. **Apply:** check the infra workflow is idle (`gh run list -w core-platform-qa-infra-infra-deploy-core.yml -L 3`), `gh workflow enable`, `gh workflow run … --ref <throwaway branch>`. Confirm success, then that the service's tasks stopped (Datadog `env:qa-infra service:<svc>` "stopped… Scaling activity", and `aws.ecs.service.running{servicename:<svc>}` stops reporting).
5. **Clean up:** close the draft PR (never mark it ready), delete the throwaway branch, run the lock `check` (`manually-lock-or-unlock-key`, key `qa-infra-infra-deploy-core`).
6. **Infra deploy from `main`:** after the main app deploy's `deploy-backend-services` has passed, enable and dispatch the workflow on `main` (assert_moving_forward is skipped on main). It should succeed in about 13 minutes with almost nothing to change, and become the latest `qa-infra-infra-aws` deployment.
7. **Finish:** `gh workflow enable core-platform-qa-infra-infra-deploy-core.yml` so normal main infra deploys resume. Leave `core-platform-qa-infra-deploy.yml` alone. Post the done note (human).

Dec 7 run: app #57 on `7277d8b9`; teardown run 47957631108 (13 destroyed, all feature-flagging); main infra run 47963949502 on `69e7e648`, success.

## 11. Collecting evidence in the qa-infra app
- **Login:** `app.qa.infra.vanta.com` uses an emailed magic link. Request it for a shared test account; the email shows up in Slack `#qa-infra-login-link` as a Slackbot email file. Read it with the Slack connector (read channel, then read file), unescape `\/`, and take the `https://app.qa.infra.vanta.com/login/verify?code=…` URL. Single-use, expires in 30 minutes. Never paste it in chat.
- **Ad-hoc GraphQL is blocked:** unsigned POSTs to `/graphql` get Cloudflare 403 "Access denied!", because the app only sends signed queries. The browser's own requests go to `/c/<org>/graphql?operation=…`; capture those in the network panel instead.
- **GraphiQL doesn't work from a machine off Tailscale:** `/graphiql` returns 200 but renders blank, and `/c/<org>/graphiql` is "Page not found". Ask the human to grab GraphiQL screenshots from their own Tailscale-connected machine, or use Datadog APM traces (search spans for the subgraph's `POST /graphql`) as proof of routing.
- **Datadog:** use the Datadog connector (spans, traces, metrics, logs). The box browser's Datadog SSO goes to Okta Verify enrollment; don't use it.
