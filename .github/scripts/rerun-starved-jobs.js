// GitHub cancels a queued job with this annotation when no hosted runner ever picked it up.
const STARVED_ANNOTATION = /^The job was not acquired by Runner of type hosted even after multiple attempts/
// The pull request workflows covered, each with the jobs that fail only because a job they need was cancelled.
const DEPENDENT_JOBS = {
  ".github/workflows/tests.yml": new Set(["formula-conclusion"]),
  ".github/workflows/cask-tests.yml": new Set(["cask-conclusion", "cask-route-verification"]),
}
// Attempts up to this one may be rerun as soon as they fail; pr-pull-sweep spaces out the later ones.
// GitHub dropped 28% of 735 macOS jobs on 2026-12-25 and 26, and as many of those requested within two
// minutes of a drop as hours after it: waiting before one of these reruns only delays the pull request.
const MAX_RERUN_ATTEMPT = 4

function neverStarted(job) {
  return job.conclusion === "cancelled" && !job.runner_id && !job.runner_name && (job.steps ?? []).length === 0
}

function runnerStarved(job, annotations) {
  return neverStarted(job) && annotations.some(annotation =>
    annotation.annotation_level === "failure" && STARVED_ANNOTATION.test(annotation.message ?? ""))
}

function classifyRun(run, jobs, annotationsByJob, repository, maxAttempt = MAX_RERUN_ATTEMPT) {
  const dependent = run.event === "pull_request" && DEPENDENT_JOBS[run.path]
  if (!dependent) return { rerun: false, reason: "not a pull request formula or cask test run" }
  if (run.repository?.full_name !== repository || run.head_repository?.full_name !== repository) {
    return { rerun: false, reason: "head is not in this repository" }
  }
  if (run.status !== "completed" || run.conclusion !== "failure") {
    return { rerun: false, reason: `run is ${run.status}/${run.conclusion}` }
  }
  if (!Number.isInteger(run.run_attempt) || run.run_attempt < 1 || run.run_attempt > maxAttempt) {
    return { rerun: false, reason: `attempt ${run.run_attempt} is outside the automatic rerun budget` }
  }
  if (jobs.length === 0 || jobs.some(job => job.run_attempt !== run.run_attempt || job.status !== "completed")) {
    return { rerun: false, reason: "job list is incomplete for this attempt" }
  }

  const unsuccessful = jobs.filter(job => !["success", "skipped"].includes(job.conclusion))
  const starved = unsuccessful.filter(job => runnerStarved(job, annotationsByJob.get(job.id) ?? []))
  if (starved.length === 0) return { rerun: false, reason: "no job was left without a runner" }

  const other = unsuccessful.filter(job => !starved.includes(job) &&
    !(job.conclusion === "failure" && dependent.has(job.name)))
  if (other.length > 0) {
    return { rerun: false, reason: `other jobs did not succeed: ${other.map(job => job.name).join(", ")}` }
  }

  return { rerun: true, starved: starved.map(job => job.name) }
}

// Reruns the failed jobs of one attempt of a run when runner starvation is all that failed it.
async function rerunStarvedRun({ github, context, core }, { id, run_attempt: attempt }, { dryRun = false, maxAttempt } = {}) {
  const { owner, repo } = context.repo
  const repository = `${owner}/${repo}`
  const skip = reason => {
    core.info(`Not rerunning run ${id}: ${reason}`)
    return { rerun: false, reason }
  }

  // The caller's view can be stale by the time this runs; only the live attempt counts.
  const { data: run } = await github.rest.actions.getWorkflowRun({ owner, repo, run_id: id })
  if (run.run_attempt !== attempt) return skip("a newer attempt already exists")

  const jobs = await github.paginate(github.rest.actions.listJobsForWorkflowRunAttempt, {
    owner, repo, run_id: run.id, attempt_number: run.run_attempt, per_page: 100,
  })
  const annotationsByJob = new Map()
  for (const job of jobs.filter(neverStarted)) {
    annotationsByJob.set(job.id, await github.paginate(github.rest.checks.listAnnotations, {
      owner, repo, check_run_id: job.id, per_page: 100,
    }))
  }
  const decision = classifyRun(run, jobs, annotationsByJob, repository, maxAttempt)
  if (!decision.rerun) return skip(decision.reason)

  const pulls = await github.paginate(github.rest.pulls.list, {
    owner, repo, state: "open", base: "main", head: `${owner}:${run.head_branch}`, per_page: 100,
  })
  if (!pulls.some(pr => pr.head.sha === run.head_sha && pr.head.repo?.full_name === repository)) {
    return skip("no open pull request still has this head")
  }

  // Rerunning an older run would cancel a newer run of the same head through its concurrency group.
  const runs = await github.paginate(github.rest.actions.listWorkflowRuns, {
    owner, repo, workflow_id: run.workflow_id, head_sha: run.head_sha, per_page: 100,
  })
  if (runs.some(other => other.id > run.id)) return skip("a newer run exists for this head")

  const starved = `no runner was acquired for: ${decision.starved.join(", ")}`
  if (dryRun) {
    core.notice(`Attempt ${run.run_attempt} of run ${run.id} not rerun in a dry run; ${starved}`)
    return decision
  }
  await github.rest.actions.reRunWorkflowFailedJobs({ owner, repo, run_id: run.id })
  core.notice(`Reran attempt ${run.run_attempt} of run ${run.id}; ${starved}`)
  return decision
}

const rerunStarvedJobs = tools => rerunStarvedRun(tools, tools.context.payload.workflow_run)

module.exports = { DEPENDENT_JOBS, MAX_RERUN_ATTEMPT, classifyRun, rerunStarvedJobs, rerunStarvedRun }
