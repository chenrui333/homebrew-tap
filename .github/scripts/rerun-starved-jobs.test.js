const assert = require("node:assert/strict")
const { readFileSync } = require("node:fs")
const test = require("node:test")
const { MAX_RERUN_ATTEMPT, classifyRun, rerunStarvedJobs } = require("./rerun-starved-jobs")

const repository = "example/homebrew-tap"
const HEAD = "a".repeat(40)
const STARVED = "The job was not acquired by Runner of type hosted even after multiple attempts"
const QUEUE_NOTICE = "Due to capacity constraints, jobs targeting macOS arm64 runners may experience longer queue times."

function workflowRun(overrides = {}) {
  return {
    id: 500, run_attempt: 1, status: "completed", conclusion: "failure", event: "pull_request",
    path: ".github/workflows/tests.yml", workflow_id: 9, head_sha: HEAD, head_branch: "bump-demo-1.0.0",
    repository: { full_name: repository }, head_repository: { full_name: repository },
    ...overrides,
  }
}

const ran = (id, name, conclusion = "success") => ({
  id, name, status: "completed", conclusion, run_attempt: 1,
  runner_id: 1000 + id, runner_name: `GitHub Actions ${1000 + id}`, steps: [{ name: "Set up job" }],
})
// Shape reported for a queued job that GitHub cancelled before any runner picked it up.
const unacquired = (id, name) => ({
  id, name, status: "completed", conclusion: "cancelled", run_attempt: 1,
  runner_id: 0, runner_name: "", steps: [],
})
const skipped = (id, name) => ({
  id, name, status: "completed", conclusion: "skipped", run_attempt: 1,
  runner_id: null, runner_name: null, steps: [],
})

function starvedMatrix() {
  return [
    ran(1, "tap-syntax"), ran(2, "set-environment"),
    ran(3, "build-formula (ubuntu-24.04, ghcr.io/homebrew/ubuntu24.04:main, ...)"),
    unacquired(4, "build-formula (macos-26, true)"),
    ran(5, "build-formula (macos-15, true)"),
    ran(6, "formula-conclusion", "failure"), skipped(7, "label-pr"),
  ]
}

const starvedAnnotations = () => new Map([[4, [
  { annotation_level: "failure", message: STARVED },
  { annotation_level: "notice", message: QUEUE_NOTICE },
]]])

test("reruns when the only unsuccessful build job never acquired a runner", () => {
  assert.deepEqual(classifyRun(workflowRun(), starvedMatrix(), starvedAnnotations(), repository), {
    rerun: true, starved: ["build-formula (macos-26, true)"],
  })
})

test("a starved Linux build is rerun although the macOS builds behind it were skipped", () => {
  const jobs = [
    ran(1, "tap-syntax"), ran(2, "set-environment"),
    unacquired(4, "build-formula (ubuntu-24.04-arm, ...)"), unacquired(5, "build-formula (ubuntu-24.04, ...)"),
    // GitHub does not expand the matrix, or the name, of a skipped job.
    skipped(8, "build-formula (${{ matrix.runner }}, ${{ matrix.cleanup }})"),
    ran(6, "formula-conclusion", "failure"), skipped(7, "label-pr"),
  ]
  assert.deepEqual(classifyRun(workflowRun(), jobs, notAcquired(4, 5), repository), {
    rerun: true, starved: ["build-formula (ubuntu-24.04-arm, ...)", "build-formula (ubuntu-24.04, ...)"],
  })
})

test("a real build failure next to a starved job is left for a maintainer", () => {
  const jobs = starvedMatrix()
  jobs[4] = ran(5, "build-formula (macos-15, true)", "failure")
  const decision = classifyRun(workflowRun(), jobs, starvedAnnotations(), repository)
  assert.equal(decision.rerun, false)
  assert.match(decision.reason, /macos-15/)
})

test("cancellations without the runner-acquisition annotation are not retried", () => {
  for (const annotations of [
    new Map(),
    new Map([[4, [{ annotation_level: "notice", message: QUEUE_NOTICE }]]]),
    new Map([[4, [{ annotation_level: "failure", message: "The operation was canceled." }]]]),
  ]) {
    assert.equal(classifyRun(workflowRun(), starvedMatrix(), annotations, repository).rerun, false)
  }
})

test("a cancelled job that had a runner is not treated as starved", () => {
  const jobs = starvedMatrix()
  jobs[3] = { ...ran(4, "build-formula (macos-26, true)", "cancelled") }
  assert.equal(classifyRun(workflowRun(), jobs, starvedAnnotations(), repository).rerun, false)
})

test("the automatic rerun budget is bounded by the run attempt", () => {
  const jobs = attempt => starvedMatrix().map(job => ({ ...job, run_attempt: attempt }))
  assert.equal(classifyRun(workflowRun({ run_attempt: 4 }), jobs(4), starvedAnnotations(), repository).rerun, true)
  assert.equal(classifyRun(workflowRun({ run_attempt: 5 }), jobs(5), starvedAnnotations(), repository).rerun, false)
  // The workflow must not filter out an attempt the script would rerun.
  assert.match(readFileSync(".github/workflows/rerun-starved-jobs.yml", "utf8"),
    new RegExp(`^      github\\.event\\.workflow_run\\.run_attempt <= ${MAX_RERUN_ATTEMPT} &&$`, "m"))
})

// Cask run 47053574859 lost a macOS test job; run 47061373200 lost only its gate and label jobs.
const caskRun = () => workflowRun({ path: ".github/workflows/cask-tests.yml" })
const caskJobs = (...jobs) => [ran(1, "generate-matrix"), ran(2, "codex (macos-15)"), ...jobs]
const notAcquired = (...ids) => new Map(ids.map(id => [id, [{ annotation_level: "failure", message: STARVED }]]))

test("a cask run is rerun when a test job or only its gate jobs never acquired a runner", () => {
  const lostTest = caskJobs(unacquired(3, "codex (macos-26)"), ran(4, "cask-conclusion", "failure"),
    ran(5, "cask-route-verification", "failure"), skipped(6, "label-pr"))
  assert.deepEqual(classifyRun(caskRun(), lostTest, notAcquired(3), repository),
    { rerun: true, starved: ["codex (macos-26)"] })
  const gates = caskJobs(ran(4, "cask-conclusion"), unacquired(5, "cask-route-verification"), unacquired(6, "label-pr"))
  assert.deepEqual(classifyRun(caskRun(), gates, notAcquired(5, 6), repository),
    { rerun: true, starved: ["cask-route-verification", "label-pr"] })
})

test("a cask test failure next to a starved job is left for a maintainer", () => {
  const jobs = caskJobs(unacquired(3, "codex (macos-26)"), ran(4, "codex (ubuntu-24.04)", "failure"),
    ran(5, "cask-conclusion", "failure"), ran(6, "cask-route-verification", "failure"))
  const decision = classifyRun(caskRun(), jobs, notAcquired(3), repository)
  assert.equal(decision.rerun, false)
  assert.match(decision.reason, /codex \(ubuntu-24\.04\)/)
})

test("a workflow's gate job names do not excuse failures in the other workflow", () => {
  const jobs = starvedMatrix()
  jobs[5] = ran(6, "cask-conclusion", "failure")
  assert.equal(classifyRun(workflowRun(), jobs, starvedAnnotations(), repository).rerun, false)
})

test("only failed same-repository pull request formula and cask runs qualify", () => {
  for (const overrides of [
    { event: "push" },
    { event: "merge_group" },
    { path: ".github/workflows/merge-gate.yml" },
    { head_repository: { full_name: "fork/homebrew-tap" } },
    { head_repository: null },
    { conclusion: "cancelled" },
    { conclusion: "success" },
    { status: "in_progress", conclusion: null },
  ]) {
    assert.equal(
      classifyRun(workflowRun(overrides), starvedMatrix(), starvedAnnotations(), repository).rerun, false,
      JSON.stringify(overrides),
    )
  }
})

test("jobs from another attempt or still running block the decision", () => {
  const stale = starvedMatrix()
  stale[0] = { ...stale[0], run_attempt: 2 }
  assert.equal(classifyRun(workflowRun(), stale, starvedAnnotations(), repository).rerun, false)

  const running = starvedMatrix()
  running[4] = { ...running[4], status: "in_progress", conclusion: null }
  assert.equal(classifyRun(workflowRun(), running, starvedAnnotations(), repository).rerun, false)
  assert.equal(classifyRun(workflowRun(), [], starvedAnnotations(), repository).rerun, false)
})

function fixture() {
  const state = {
    run: workflowRun(), jobs: starvedMatrix(), annotations: starvedAnnotations(),
    pulls: [{ number: 7, head: { sha: HEAD, repo: { full_name: repository } } }],
    runs: [{ id: 500 }], reruns: [], annotationReads: [], notices: [],
  }
  const listJobsForWorkflowRunAttempt = async () => {}
  const listAnnotations = async () => {}
  const list = async () => {}
  const listWorkflowRuns = async () => {}
  const github = {
    paginate: async (route, params) => {
      if (route === listJobsForWorkflowRunAttempt) {
        assert.equal(params.attempt_number, state.run.run_attempt)
        return structuredClone(state.jobs)
      }
      if (route === listAnnotations) {
        state.annotationReads.push(params.check_run_id)
        return structuredClone(state.annotations.get(params.check_run_id) ?? [])
      }
      if (route === list) {
        assert.deepEqual(
          { state: params.state, base: params.base, head: params.head },
          { state: "open", base: "main", head: "example:bump-demo-1.0.0" },
        )
        return structuredClone(state.pulls)
      }
      if (route === listWorkflowRuns) {
        assert.deepEqual({ workflow_id: params.workflow_id, head_sha: params.head_sha }, { workflow_id: 9, head_sha: HEAD })
        return structuredClone(state.runs)
      }
      throw new Error("Unexpected pagination route")
    },
    rest: {
      actions: {
        getWorkflowRun: async ({ run_id }) => {
          assert.equal(run_id, 500)
          return { data: structuredClone(state.run) }
        },
        listJobsForWorkflowRunAttempt, listWorkflowRuns,
        reRunWorkflowFailedJobs: async ({ run_id }) => { state.reruns.push(run_id) },
      },
      checks: { listAnnotations },
      pulls: { list },
    },
  }
  const context = {
    repo: { owner: "example", repo: "homebrew-tap" },
    payload: { workflow_run: { id: 500, run_attempt: 1 } },
  }
  const core = { info: () => {}, notice: message => state.notices.push(message) }
  return { state, run: () => rerunStarvedJobs({ github, context, core }) }
}

test("reruns the failed jobs of the newest run on the current PR head once", async () => {
  const { state, run } = fixture()
  assert.equal((await run()).rerun, true)
  assert.deepEqual(state.reruns, [500])
  assert.deepEqual(state.annotationReads, [4])
  assert.match(state.notices[0], /macos-26/)
})

test("does not rerun an attempt that was already superseded", async () => {
  const { state, run } = fixture()
  state.run.run_attempt = 2
  state.run.status = "in_progress"
  state.run.conclusion = null
  assert.equal((await run()).rerun, false)
  assert.deepEqual(state.reruns, [])
})

test("does not rerun after the PR head moved or the PR closed", async () => {
  for (const pulls of [[], [{ number: 7, head: { sha: "b".repeat(40), repo: { full_name: repository } } }]]) {
    const { state, run } = fixture()
    state.pulls = pulls
    assert.equal((await run()).rerun, false)
    assert.deepEqual(state.reruns, [])
  }
})

test("does not rerun an older run when a newer run exists for the head", async () => {
  const { state, run } = fixture()
  state.runs = [{ id: 500 }, { id: 501 }]
  assert.equal((await run()).rerun, false)
  assert.deepEqual(state.reruns, [])
})

test("does not rerun real failures", async () => {
  const { state, run } = fixture()
  state.jobs[2] = ran(3, "build-formula (ubuntu-24.04, ghcr.io/homebrew/ubuntu24.04:main, ...)", "failure")
  assert.equal((await run()).rerun, false)
  assert.deepEqual(state.reruns, [])
})

// ubuntu-slim left these jobs without a runner for 5 to 15 minutes on 2026-12-03 while ubuntu-latest
// placed its jobs within seconds; two rerun jobs were never placed, so their starved runs stayed failed.
for (const [path, job] of [
  [".github/workflows/rerun-starved-jobs.yml", "rerun"],
  [".github/workflows/pr-pull-sweep.yml", "sweep"],
  [".github/workflows/tests.yml", "set-environment"],
  [".github/workflows/tests.yml", "conclusion"],
  [".github/workflows/tests.yml", "label-pr"],
  [".github/workflows/cask-tests.yml", "conclusion"],
  [".github/workflows/cask-tests.yml", "route-verification"],
  [".github/workflows/cask-tests.yml", "label-pr"],
  [".github/workflows/formula-merge.yml", "cancel-stale-auto-merge"],
  [".github/workflows/formula-merge.yml", "merge"],
  [".github/workflows/publish-cask.yml", "cask-merge"],
  [".github/workflows/renovate-workflow-automerge.yml", "classify"],
  [".github/workflows/renovate-workflow-automerge.yml", "cancel-stale-auto-merge"],
  [".github/workflows/renovate-workflow-automerge.yml", "merge"],
]) {
  test(`${path} job ${job} gates or recovers PRs on a standard runner`, () => {
    const body = readFileSync(path, "utf8").split(`\n  ${job}:\n`)[1].split(/\n  [\w-]+:\n/)[0]
    assert.match(body.match(/^    runs-on: (\S+)/m)?.[1] ?? "", /^ubuntu-(latest|\d+\.\d+)$/)
  })
}
