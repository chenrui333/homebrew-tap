const { CLEAR, HOLD_LABEL, finalReview, octokitRead } = require("./final-review")
const { isMacosJob } = require("./macos-demand")
const { DEPENDENT_JOBS, MAX_RERUN_ATTEMPT, rerunStarvedRun } = require("./rerun-starved-jobs")

const PUBLISHED_LABEL = "CI-published-bottle-commits"
const PUBLISHED_HEAD_CONTEXT = "homebrew-tap/published-bottle-head"
const TESTS = ".github/workflows/tests.yml"
const PUBLISH = ".github/workflows/publish.yml"
const MERGE = ".github/workflows/formula-merge.yml"
// The run-name each workflow gives its manual dispatches; the only link from such a run to its PR.
const DISPATCH_TITLE = { [PUBLISH]: "brew pr-pull", [MERGE]: "brew formula-merge" }
// Actions drops events it cannot start within 30 minutes; a younger one may still be delivered.
const GRACE_MS = 30 * 60 * 1000
// Bounds what one sweep can dispatch, and separately examine for a rerun, if a classification is ever wrong.
const MAX_DISPATCHES = 5
const HOUR_MS = 60 * 60 * 1000
// The formula and cask test workflows whose starved runs can be rerun.
const TEST_WORKFLOWS = Object.keys(DEPENDENT_JOBS).map(path => path.split("/").at(-1))
// rerun-starved-jobs can spend its immediate reruns inside one runner shortage, so each later attempt
// waits long enough for a shortage to pass. Attempt 8 is the last one started automatically.
const LATE_COOLDOWN_MS = 6 * HOUR_MS
const MAX_LATE_ATTEMPT = 7
// A rerun keeps its run's creation time, and GitHub refuses to rerun a run after 30 days.
const STARVED_CREATED_MS = 14 * 24 * HOUR_MS
// A run cancelled this often is being stopped on purpose.
const MAX_CANCELLED_ATTEMPT = 2
// With this many macOS jobs waiting for a runner, a rerun would only join the queue and starve again.
const MACOS_BACKLOG = 4
// GitHub gives up on a job queued for a day; runs still listed as active long after that are stuck.
const ACTIVE_RUN_MS = 48 * HOUR_MS
// Event-driven sweeps are at least this far apart; each one examines the next slice of failed runs.
const ROTATION_MS = 10 * 60 * 1000

const newest = runs => runs.toSorted((a, b) => a.created_at.localeCompare(b.created_at) || a.id - b.id).at(-1)
const headRuns = (pull, runs) => runs.filter(run => run.head_sha === pull.head.sha)
const headTests = (pull, runs) =>
  newest(headRuns(pull, runs).filter(run => run.path === TESTS && run.event === "pull_request"))
const active = run => run.status !== "completed"
const none = reason => ({ action: "none", reason })
const attention = reason => ({ action: "attention", reason })

// The merge gate reads the checks of every run on the head, so a cancelled run blocks the merge even after
// another run of its workflow passed. On a published head a rerun is only the short check; elsewhere it
// repeats the builds, so there only a workflow's newest run is worth it.
function cancelledRun(pull, runs, bottled) {
  const checks = headRuns(pull, runs).filter(run => run.event === "pull_request")
  return checks.filter(run => run.conclusion === "cancelled" &&
    (bottled || run === newest(checks.filter(({ path }) => path === run.path))) &&
    // A rerun would cancel, or be cancelled by, another run of the workflow through its concurrency group.
    !checks.some(other => other.path === run.path && active(other))).sort((a, b) => a.id - b.id)[0]
}

// Decides what a pr-pull PR needs from the runs on its head and the manual dispatches already made for it.
// A dropped event leaves no run behind, so only a head no attempt has judged is re-dispatched, and only once:
// the dispatch itself becomes the attempt the next sweep sees.
function classify({ pull, repository, published, runs, dispatches, now }) {
  const labels = new Set(pull.labels.map(label => label.name))
  const held = labels.has("in progress"), forReview = labels.has(HOLD_LABEL)
  // The publisher adds "in progress" to a head it holds for review; alone, it is a person's hold.
  if (!labels.has("pr-pull") || (held && !forReview) || pull.draft || pull.base.ref !== "main" ||
      pull.head.repo?.full_name !== repository || pull.user?.type === "Bot") {
    return none("not eligible for publication")
  }

  const onHead = headRuns(pull, runs)
  const tests = headTests(pull, runs)
  const bottled = labels.has(PUBLISHED_LABEL) && published
  if (!tests) {
    return bottled
      ? attention("no CI run started on the published bottle head; replay its push")
      : none("no CI run on the current head")
  }
  if (active(tests)) return none("CI is still running")
  // A reviewer needs the short check of a held published head; a held build stays stopped.
  const cancelled = (bottled || (!held && labels.has("CI-no-bottles"))) && cancelledRun(pull, runs, bottled)
  if (cancelled) {
    const reason = `attempt ${cancelled.run_attempt} of required CI run ${cancelled.id} was cancelled`
    return cancelled.run_attempt > MAX_CANCELLED_ATTEMPT || now - Date.parse(cancelled.created_at) > STARVED_CREATED_MS
      ? attention(`${reason}; rerun it or push a new head`) : { action: "rerun", run: cancelled, reason }
  }
  if (tests.conclusion !== "success") {
    return bottled ? attention("CI failed on the published bottle head") : none("CI did not pass on the current head")
  }
  if (now - Date.parse(tests.updated_at) < GRACE_MS) return none("CI finished recently")

  const workflow = bottled || labels.has("CI-no-bottles") ? MERGE : PUBLISH
  // Before publication this label is an instruction to the publisher, not a hold on source CI.
  if (workflow === MERGE && forReview) return attention(`${pull.head.sha} is held for final review`)
  if (held) return none("held before publication")
  const retries = dispatches.filter(run => run.path === workflow &&
    run.display_title === `${DISPATCH_TITLE[workflow]} #${pull.number}` && run.created_at >= tests.created_at)
  // formula-merge runs on every PR event and succeeds when it declines, so only a live one is evidence.
  const started = [...onHead.filter(run => workflow === MERGE
    ? run.path === MERGE && active(run)
    : run.path === PUBLISH && run.conclusion !== "skipped"), ...retries]
  // Neither workflow acts on a head whose CI has not finished: publish rejects it before changing
  // anything. An attempt that ended before then is not evidence about the green head.
  const premature = started.filter(run => !active(run) && run.updated_at < tests.updated_at)
  const attempts = started.filter(run => !premature.includes(run))
  if (attempts.some(active)) return none(`${DISPATCH_TITLE[workflow]} is queued or running`)
  if (!attempts.length) {
    if (workflow === MERGE) {
      return { action: "dispatch", workflow: "formula-merge.yml", reason: "CI passed but formula-merge never merged the PR" }
    }
    const reason = premature.length
      ? `${DISPATCH_TITLE[PUBLISH]} run ${newest(premature).id} ended ${newest(premature).conclusion} before CI finished`
      : "pr-pull never started a publish run"
    return { action: "dispatch", workflow: "publish.yml", reason }
  }
  const last = newest(attempts)
  const reason = `${DISPATCH_TITLE[workflow]} run ${last.id} ended ${last.conclusion} and left the PR open`
  if (workflow !== PUBLISH || last.conclusion === "success" || retries.length) return attention(reason)
  // The caller still has to rule out that the failed run uploaded anything.
  if (now - Date.parse(last.updated_at) < RETRY_COOLDOWN_MS) return none(`${reason}; waiting before one retry`)
  return { action: "retry", workflow: "publish.yml", reason, attempts: attempts.map(run => run.id) }
}

// The shared token's quota resets every hour; a publication that ran out of it can succeed after that.
const RETRY_COOLDOWN_MS = 60 * 60 * 1000
// The first step of publish.yml that writes outside the run, apart from provenance records.
const UPLOAD_STEP = "Upload bottles"
// The step that fails the run when the upload step gave up before its first upload.
const NOTHING_UPLOADED_STEP = "Fail a publication that uploaded nothing"

// Only a publication that uploaded nothing can be repeated as a first publication.
async function uploadedNothing(github, repo, runIds) {
  for (const run_id of runIds) {
    const jobs = await github.paginate(github.rest.actions.listJobsForWorkflowRun, {
      ...repo, run_id, filter: "all", per_page: 100,
    })
    if (!jobs.length || jobs.some(({ status, steps = [] }) => status !== "completed" ||
        (steps.some(step => step.name === UPLOAD_STEP && step.conclusion !== "skipped") &&
          !steps.some(step => step.name === NOTHING_UPLOADED_STEP && step.conclusion === "failure")))) return false
  }
  return true
}

async function publishedHead(github, repo, ref) {
  const { data } = await github.rest.repos.listCommitStatusesForRef({ ...repo, ref, per_page: 100 })
  // Statuses are newest first; only the latest bot-authored status for the context counts.
  return data.find(status => status.context === PUBLISHED_HEAD_CONTEXT &&
    status.creator?.login === "github-actions[bot]")?.state === "success"
}

// Counts macOS test jobs waiting for a runner, and stops reading once that is a backlog.
async function queuedMacosJobs(github, repo, now) {
  let queued = 0
  for (const workflow of TEST_WORKFLOWS) {
    for (const status of ["queued", "in_progress"]) {
      const runs = await github.paginate(github.rest.actions.listWorkflowRuns, {
        ...repo, workflow_id: workflow, status, per_page: 100,
      })
      for (const run of runs.filter(run => now - Date.parse(run.run_started_at) < ACTIVE_RUN_MS)) {
        const jobs = await github.paginate(github.rest.actions.listJobsForWorkflowRun, {
          ...repo, run_id: run.id, per_page: 100,
        })
        queued += jobs.filter(job => job.status === "queued" && isMacosJob(job)).length
        if (queued >= MACOS_BACKLOG) return queued
      }
    }
  }
  return queued
}

async function sweep(tools, { now = Date.now(), dryRun = false } = {}) {
  const { github, context, core } = tools
  const repo = context.repo
  const repository = `${repo.owner}/${repo.repo}`
  const pulls = (await github.paginate(github.rest.pulls.list, { ...repo, state: "open", base: "main", per_page: 100 }))
    .sort((a, b) => a.number - b.number)

  const candidates = []
  for (const pull of pulls.filter(pull => pull.labels.some(label => label.name === "pr-pull"))) {
    const runs = await github.paginate(github.rest.actions.listWorkflowRunsForRepo, {
      ...repo, head_sha: pull.head.sha, per_page: 100,
    })
    const published = pull.labels.some(label => label.name === PUBLISHED_LABEL) &&
      await publishedHead(github, repo, pull.head.sha)
    candidates.push({ pull, runs, published })
  }

  // Only a dispatch made after a candidate head's CI began can be an attempt for it. Read every one
  // since the oldest such run: a single page would let the evidence scroll off and repeat a dispatch.
  const since = candidates.map(({ pull, runs }) => headTests(pull, runs)?.created_at).filter(Boolean).sort()[0]
  const dispatches = []
  for (const workflow of since ? [PUBLISH, MERGE] : []) {
    dispatches.push(...await github.paginate(github.rest.actions.listWorkflowRuns, {
      ...repo, workflow_id: workflow.split("/").at(-1), event: "workflow_dispatch", created: `>=${since}`, per_page: 100,
    }))
  }

  const results = []
  let dispatched = 0
  for (const { pull, runs, published } of candidates) {
    let result = classify({ pull, repository, published, runs, dispatches, now })
    if (result.workflow === "formula-merge.yml") {
      const review = await finalReview({ read: octokitRead(github), repository, number: pull.number, sha: pull.head.sha })
      if (review !== CLEAR) result = attention(`${pull.head.sha} is not reviewed: ${review}`)
    }
    if (result.action === "retry") {
      const { attempts, workflow, reason } = result
      result = await uploadedNothing(github, repo, attempts)
        ? { action: "dispatch", workflow, reason: `${reason} before uploading anything` } : attention(reason)
    }
    if (result.action === "rerun") {
      // The listing can be old by now, and a person may have rerun it.
      const { data: live } = await github.rest.actions.getWorkflowRun({ ...repo, run_id: result.run.id })
      if (active(live) || live.run_attempt !== result.run.run_attempt) result = none("the cancelled CI run was rerun already")
    }
    results.push({ number: pull.number, ...result })
    const line = `#${pull.number}: ${result.reason}`
    if (result.action === "attention") core.warning(line)
    else if (result.action === "rerun") {
      if (dryRun || dispatched === MAX_DISPATCHES) core.notice(`${line}; not rerun`)
      else {
        await github.rest.actions.reRunWorkflow({ ...repo, run_id: result.run.id })
        dispatched += 1
        core.notice(`${line}; rerun`)
      }
    } else if (result.action !== "dispatch") core.info(line)
    else if (dryRun || dispatched === MAX_DISPATCHES) core.notice(`${line}; ${result.workflow} not dispatched`)
    else {
      await github.rest.actions.createWorkflowDispatch({
        ...repo, workflow_id: result.workflow, ref: "main",
        // A swept head has never been published, so its upload must not run in repair mode.
        inputs: { pr_number: String(pull.number), ...(result.workflow === "publish.yml" && { repair: "false" }) },
      })
      dispatched += 1
      core.notice(`${line}; dispatched ${result.workflow}`)
    }
  }

  // rerun-starved-jobs acts on a run's completion event and only up to MAX_RERUN_ATTEMPT. When that event is
  // dropped, its job gets no runner, or a shortage outlasts those reruns, the starved run stays failed; the
  // same policy decides here, past the grace period or, once those are spent, the longer cooldown.
  // One listing per workflow finds the failed runs of every open head, so a PR costs nothing until its CI fails.
  const heads = new Map(pulls.filter(pull => pull.head.repo?.full_name === repository).map(pull => [pull.head.sha, pull]))
  const failed = []
  for (const workflow of heads.size ? TEST_WORKFLOWS : []) {
    failed.push(...(await github.paginate(github.rest.actions.listWorkflowRuns, {
      ...repo, workflow_id: workflow, event: "pull_request", status: "failure",
      created: `>=${new Date(now - STARVED_CREATED_MS).toISOString()}`, per_page: 100,
    })).filter(run => heads.has(run.head_sha) && run.run_attempt <= MAX_LATE_ATTEMPT &&
      now - Date.parse(run.updated_at) >= (run.run_attempt <= MAX_RERUN_ATTEMPT ? GRACE_MS : LATE_COOLDOWN_MS)))
  }
  if (!failed.length) return results
  failed.sort((a, b) => a.id - b.id)
  let backlog = await queuedMacosJobs(github, repo, now)
  // Most failed runs are real failures, examined again by every sweep until they leave the window.
  // Examine a bounded slice that advances with time, so a starved run is reached within a few sweeps.
  const first = Math.floor(now / ROTATION_MS) * MAX_DISPATCHES
  const examined = failed.length <= MAX_DISPATCHES ? failed
    : Array.from({ length: MAX_DISPATCHES }, (_, index) => failed[(first + index) % failed.length])
  for (const tests of examined) {
    if (backlog >= MACOS_BACKLOG) {
      core.notice(`Not examining more failed CI runs: at least ${backlog} macOS jobs are waiting for a runner`)
      break
    }
    const decision = await rerunStarvedRun(tools, tests, { dryRun, maxAttempt: MAX_LATE_ATTEMPT })
    if (!decision.rerun) continue
    // Starved jobs are almost always macOS ones; counting them all errs towards a shorter queue.
    backlog += decision.starved.length
    results.push({
      number: heads.get(tests.head_sha).number, action: "rerun",
      reason: `attempt ${tests.run_attempt} of CI run ${tests.id} never acquired a runner for: ${decision.starved.join(", ")}`,
    })
  }
  return results
}

module.exports = { DISPATCH_TITLE, GRACE_MS, LATE_COOLDOWN_MS, classify, sweep }
