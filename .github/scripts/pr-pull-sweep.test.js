const assert = require("node:assert/strict")
const { readFileSync } = require("node:fs")
const test = require("node:test")
const { DISPATCH_TITLE, GRACE_MS, LATE_COOLDOWN_MS, classify, sweep } = require("./pr-pull-sweep")

const repository = "chenrui333/homebrew-tap"
const HEAD = "a".repeat(40), OLD = "b".repeat(40)
const TESTS = ".github/workflows/tests.yml"
const CASK_TESTS = ".github/workflows/cask-tests.yml"
const PUBLISH = ".github/workflows/publish.yml"
const MERGE = ".github/workflows/formula-merge.yml"
const FINISHED = Date.parse("2026-12-02T17:31:16Z")
const now = FINISHED + GRACE_MS

const pull = (labels = ["pr-pull"], overrides = {}) => ({
  number: 15260, draft: false, base: { ref: "main" }, user: { type: "User" },
  head: { sha: HEAD, repo: { full_name: repository } },
  labels: labels.map(name => ({ name })), ...overrides,
})
let nextId = 1
const run = (path, overrides = {}) => ({
  id: nextId++, path, head_sha: HEAD, status: "completed", conclusion: "success",
  event: [TESTS, CASK_TESTS].includes(path) ? "pull_request" : "pull_request_target", display_title: "cargo-readme 3.4.2",
  created_at: "2026-12-02T14:01:25Z", updated_at: "2026-12-02T17:31:16Z", ...overrides,
})
const dispatch = (path, overrides = {}) => run(path, {
  event: "workflow_dispatch", head_sha: OLD, display_title: `${DISPATCH_TITLE[path]} #15260`,
  created_at: "2026-12-03T06:01:31Z", ...overrides,
})
const decide = ({ labels, overrides, published = false, runs = [run(TESTS)], dispatches = [], at = now } = {}) =>
  classify({ pull: pull(labels, overrides), repository, published, runs, dispatches, now: at })
const publishedLabels = ["pr-pull", "CI-published-bottle-commits"]

test("a green head whose pr-pull label never started a publish run is re-dispatched", () => {
  // Label events for other labels still create a skipped run; they are not publication attempts.
  const result = decide({ runs: [run(TESTS), run(PUBLISH, { conclusion: "skipped" })] })
  assert.deepEqual([result.action, result.workflow], ["dispatch", "publish.yml"])
})

test("a late event can still arrive inside the grace period", () => {
  assert.equal(decide({ at: now - 1 }).action, "none")
})

for (const [name, runs] of [
  ["CI is still running", [run(TESTS, { status: "in_progress", conclusion: null })]],
  ["CI failed after the label was added", [run(TESTS, { conclusion: "failure" })]],
  ["only an older head passed CI", [run(TESTS, { head_sha: OLD })]],
  ["a newer rerun on the head is still running",
    [run(TESTS), run(TESTS, { status: "in_progress", conclusion: null, created_at: "2026-12-02T18:00:00Z" })]],
  ["the publish run is waiting in the publisher queue",
    [run(TESTS), run(PUBLISH, { status: "queued", conclusion: null })]],
]) {
  test(`publication is left alone while ${name}`, () => {
    assert.equal(decide({ runs }).action, "none")
  })
}

for (const [name, overrides, labels] of [
  ["a held PR", {}, ["pr-pull", "in progress"]],
  ["a draft", { draft: true }],
  ["a fork", { head: { sha: HEAD, repo: { full_name: "fork/homebrew-tap" } } }],
  ["a bot-authored PR", { user: { type: "Bot" } }],
  ["another base branch", { base: { ref: "release" } }],
]) {
  test(`${name} is never dispatched`, () => {
    assert.equal(decide({ labels, overrides }).action, "none")
  })
}

const RETRY_COOLDOWN_MS = 60 * 60 * 1000

test("a failed publish run is a candidate for one retry after an hour", () => {
  const failed = run(PUBLISH, { conclusion: "failure" })
  const at = FINISHED + RETRY_COOLDOWN_MS
  assert.equal(decide({ runs: [run(TESTS), failed], at: at - 1 }).action, "none")
  const result = decide({ runs: [run(TESTS), failed], at })
  assert.deepEqual([result.action, result.attempts], ["retry", [failed.id]])
  assert.match(result.reason, new RegExp(`run ${failed.id} ended failure`))
  // The dispatch is the retry; another failure needs a maintainer.
  assert.equal(decide({ runs: [run(TESTS), failed], dispatches: [dispatch(PUBLISH, { conclusion: "failure" })],
    at: Date.parse("2026-12-05T00:00:00Z") }).action, "attention")
})

test("a publish run that succeeded without merging or publishing is not retried", () => {
  assert.equal(decide({ runs: [run(TESTS), run(PUBLISH)], at: FINISHED + RETRY_COOLDOWN_MS }).action, "attention")
})

test("a head is re-dispatched once: the earlier dispatch for this PR is the attempt", () => {
  assert.equal(decide({ dispatches: [dispatch(PUBLISH, { conclusion: "failure" })] }).action, "attention")
  assert.equal(decide({ dispatches: [dispatch(PUBLISH, { status: "queued", conclusion: null })] }).action, "none")
})

test("an attempt that ended before CI finished on the head is not that head's attempt", () => {
  // Publish run 47139508597 failed its admission 12 minutes before tests run 47077335579 turned green.
  const early = { conclusion: "failure", created_at: "2026-12-02T17:19:23Z", updated_at: "2026-12-02T17:19:37Z" }
  for (const options of [{ runs: [run(TESTS), run(PUBLISH, early)] }, { dispatches: [dispatch(PUBLISH, early)] }]) {
    const result = decide(options)
    assert.deepEqual([result.action, result.workflow], ["dispatch", "publish.yml"])
    assert.match(result.reason, /ended failure before CI finished/)
  }
  const retried = decide({ runs: [run(TESTS), run(PUBLISH, early)], dispatches: [dispatch(PUBLISH, { conclusion: "failure" })] })
  assert.equal(retried.action, "attention")
})

test("dispatches for another PR, another workflow or an earlier head do not count", () => {
  const result = decide({ dispatches: [
    dispatch(PUBLISH, { display_title: "brew pr-pull #1526" }),
    dispatch(PUBLISH, { display_title: "brew pr-pull #152600" }),
    dispatch(MERGE),
    dispatch(PUBLISH, { created_at: "2026-12-02T13:00:00Z" }),
  ] })
  assert.deepEqual([result.action, result.workflow], ["dispatch", "publish.yml"])
})

test("a published bottle head whose push never started CI is reported, not dispatched", () => {
  const result = decide({ labels: publishedLabels, published: true, runs: [run(TESTS, { head_sha: OLD })] })
  assert.equal(result.action, "attention")
  assert.match(result.reason, /replay its push/)
})

test("a published head with green CI and no merge is handed back to formula-merge", () => {
  // formula-merge succeeds when it declines, so its finished event runs are not evidence of a merge attempt.
  const result = decide({ labels: publishedLabels, published: true, runs: [run(TESTS), run(MERGE)] })
  assert.deepEqual([result.action, result.workflow], ["dispatch", "formula-merge.yml"])
})

test("the review hold allows source publication but prevents dispatching a published head for merge", () => {
  const hold = "CI-hold-published-head"
  assert.equal(decide({ labels: ["pr-pull", hold] }).workflow, "publish.yml")
  assert.equal(decide({ labels: [...publishedLabels, hold], published: false }).workflow, "publish.yml")
  assert.equal(decide({ labels: ["pr-pull", hold, "in progress"] }).action, "none")
  for (const labels of [[...publishedLabels, hold], [...publishedLabels, hold, "in progress"], ["pr-pull", "CI-no-bottles", hold]]) {
    const result = decide({ labels, published: true })
    assert.equal(result.action, "attention")
    assert.match(result.reason, /held for final review/)
  }
  // A person's hold says nothing about a review.
  assert.equal(decide({ labels: [...publishedLabels, "in progress"], published: true }).action, "none")
})

test("a formula-merge run still waiting on the head owns the merge", () => {
  const runs = [run(TESTS), run(MERGE, { status: "in_progress", conclusion: null })]
  assert.equal(decide({ labels: publishedLabels, published: true, runs }).action, "none")
})

test("a formula-merge re-dispatch that left the PR open is reported", () => {
  const result = decide({ labels: publishedLabels, published: true, dispatches: [dispatch(MERGE)] })
  assert.equal(result.action, "attention")
})

test("a no-bottles PR skips publication and goes straight to formula-merge", () => {
  const result = decide({ labels: ["pr-pull", "CI-no-bottles"] })
  assert.deepEqual([result.action, result.workflow], ["dispatch", "formula-merge.yml"])
})

test("a published label without the head status still needs publication", () => {
  const result = decide({ labels: publishedLabels, published: false })
  assert.deepEqual([result.action, result.workflow], ["dispatch", "publish.yml"])
})

test("failed CI on a published head is reported", () => {
  const runs = [run(TESTS, { conclusion: "failure" })]
  assert.equal(decide({ labels: publishedLabels, published: true, runs }).action, "attention")
})

function fixture(pulls, {
  statuses = [], history = ["pr-pull"], testsStarted = {}, dispatches = [], ci = {}, ciPath = TESTS, jobs = [], annotations = [], active = [],
} = {}) {
  const list = async () => {}, listWorkflowRunsForRepo = async () => {}, listWorkflowRuns = async () => {}
  const listJobsForWorkflowRunAttempt = async () => {}, listAnnotations = async () => {}
  const listJobsForWorkflowRun = async () => {}
  const dispatched = [], messages = [], dispatchQueries = [], failureQueries = [], reruns = [], calls = []
  const headCi = new Map()
  const tests = sha => {
    if (!headCi.has(sha)) {
      headCi.set(sha, run(ciPath, { head_sha: sha, created_at: testsStarted[sha] ?? "2026-12-02T14:01:25Z", ...ci }))
    }
    return headCi.get(sha)
  }
  const github = {
    paginate: async (route, params) => {
      if (route === list) return calls.push("pulls") && pulls
      if (/^GET \/repos\/chenrui333\/homebrew-tap\/issues\/\d+\/events$/.test(route)) {
        if (history instanceof Error) throw history
        return history.map(name => ({ event: "labeled", label: { name }, created_at: "2026-12-02T14:00:00Z" }))
      }
      if (/^GET \/repos\/chenrui333\/homebrew-tap\/commits\/\w+\/statuses$/.test(route)) return statuses
      if (route === listWorkflowRunsForRepo) return calls.push("head runs") && [tests(params.head_sha)]
      if (route === listWorkflowRuns && params.status === "failure") {
        calls.push("failed runs")
        failureQueries.push(params)
        return pulls.map(({ head }) => tests(head.sha))
          .filter(({ conclusion, path }) => conclusion === "failure" && path.endsWith(`/${params.workflow_id}`))
      }
      if (route === listWorkflowRuns && params.status) {
        calls.push("active runs")
        return active.filter(({ status, path }) => status === params.status && path.endsWith(`/${params.workflow_id}`))
      }
      if (route === listJobsForWorkflowRun) {
        return calls.push("active jobs") && active.find(({ id }) => id === params.run_id).jobs
      }
      if (route === listWorkflowRuns && params.head_sha) return calls.push("head runs") && [tests(params.head_sha)]
      if (route === listWorkflowRuns) {
        calls.push("dispatches")
        dispatchQueries.push(params)
        return dispatches.filter(({ path }) => path.endsWith(`/${params.workflow_id}`))
      }
      if (route === listJobsForWorkflowRunAttempt) return calls.push("jobs") && jobs
      if (route === listAnnotations) return calls.push("annotations") && annotations
      throw new Error("Unexpected pagination")
    },
    rest: {
      pulls: { list },
      repos: { listCommitStatusesForRef: async () => calls.push("statuses") && { data: statuses } },
      actions: {
        listWorkflowRunsForRepo, listWorkflowRuns, listJobsForWorkflowRunAttempt, listJobsForWorkflowRun,
        createWorkflowDispatch: async request => { dispatched.push(request) },
        getWorkflowRun: async ({ run_id }) =>
          calls.push("run") && { data: [...headCi.values()].find(({ id }) => id === run_id) },
        reRunWorkflowFailedJobs: async ({ run_id }) => { reruns.push(run_id) },
      },
      checks: { listAnnotations },
    },
  }
  const log = level => message => messages.push(`${level}: ${message}`)
  const core = { info: log("info"), notice: log("notice"), warning: log("warning") }
  const context = { repo: { owner: "chenrui333", repo: "homebrew-tap" } }
  return { github, context, core, dispatched, messages, dispatchQueries, failureQueries, reruns, calls }
}

test("the sweep dispatches each stalled PR from main with its number, oldest first", async () => {
  const state = fixture([
    pull(["pr-pull"], { number: 15262 }), pull(["go"], { number: 15261 }), pull(["pr-pull"], { number: 15260 }),
  ])
  await sweep(state, { now })
  assert.deepEqual(state.dispatched, [15260, 15262].map(number => ({
    owner: "chenrui333", repo: "homebrew-tap", workflow_id: "publish.yml", ref: "main",
    // Repair mode would let a first publication push a bottle commit past a failed upload.
    inputs: { pr_number: String(number), repair: "false" },
  })))
})

test("a formula-merge dispatch carries only the PR number", async () => {
  const state = fixture([pull(["pr-pull", "CI-no-bottles"])])
  await sweep(state, { now })
  assert.deepEqual(state.dispatched.map(request => [request.workflow_id, request.inputs]),
    [["formula-merge.yml", { pr_number: "15260" }]])
})

test("an earlier dispatch still counts after more than a page of newer ones", async () => {
  const later = { [OLD]: "2026-12-02T14:05:00Z" }
  const state = fixture([
    pull(["pr-pull"], { number: 15262, head: { sha: OLD, repo: { full_name: repository } } }), pull(),
  ], {
    testsStarted: later,
    dispatches: [
      dispatch(PUBLISH, { conclusion: "failure" }),
      ...Array.from({ length: 150 }, (_, index) => dispatch(PUBLISH, { display_title: `brew pr-pull #${index + 1}` })),
    ],
  })
  const results = await sweep(state, { now })
  assert.deepEqual(results.map(({ number, action }) => [number, action]), [[15260, "attention"], [15262, "dispatch"]])
  assert.deepEqual(state.dispatched.map(request => request.inputs.pr_number), ["15262"])
  // Every dispatch since the oldest candidate head's CI began is read, through pagination.
  assert.deepEqual(state.dispatchQueries.map(({ workflow_id, event, created }) => [workflow_id, event, created]), [
    ["publish.yml", "workflow_dispatch", ">=2026-12-02T14:01:25Z"],
    ["formula-merge.yml", "workflow_dispatch", ">=2026-12-02T14:01:25Z"],
  ])
})

test("only the newest bot-authored published-head status selects formula-merge", async () => {
  const status = (state, login = "github-actions[bot]") =>
    ({ context: "homebrew-tap/published-bottle-head", state, creator: { login } })
  for (const [statuses, workflow] of [
    [[status("success")], "formula-merge.yml"],
    [[status("failure"), status("success")], "publish.yml"],
    [[status("success", "someone")], "publish.yml"],
  ]) {
    const state = fixture([pull(publishedLabels)], { statuses })
    await sweep(state, { now })
    assert.deepEqual(state.dispatched.map(request => request.workflow_id), [workflow])
  }
})

test("a head whose hold was only removed is reported, not dispatched, until the owner reviews it", async () => {
  const published = { context: "homebrew-tap/published-bottle-head", state: "success", creator: { login: "github-actions[bot]" } }
  const review = { context: "homebrew-tap/final-review", state: "success", creator: { login: "chenrui333", type: "User" },
    created_at: "2026-12-02T18:00:00Z" }
  const history = ["CI-hold-published-head", "pr-pull"]
  for (const labels of [publishedLabels, ["pr-pull", "CI-no-bottles"]]) {
    const waiting = fixture([pull(labels)], { statuses: [published], history })
    assert.deepEqual((await sweep(waiting, { now })).map(({ action }) => action), ["attention"])
    assert.deepEqual(waiting.dispatched, [])
    assert.match(waiting.messages.join("\n"), new RegExp(`warning: #15260: ${HEAD} is not reviewed: `))
    const reviewed = fixture([pull(labels)], { statuses: [review, published], history })
    await sweep(reviewed, { now })
    assert.deepEqual(reviewed.dispatched.map(request => request.workflow_id), ["formula-merge.yml"])
  }
  await assert.rejects(sweep(fixture([pull(["pr-pull", "CI-no-bottles"])], { history: new Error("HTTP 502") }), { now }), /502/)
})

test("a dry run reports what it would dispatch without dispatching", async () => {
  const state = fixture([pull()])
  const results = await sweep(state, { now, dryRun: true })
  assert.deepEqual(state.dispatched, [])
  assert.deepEqual(results.map(({ number, action }) => [number, action]), [[15260, "dispatch"]])
  assert.match(state.messages.join("\n"), /notice: #15260: .*publish\.yml not dispatched/)
})

test("one sweep starts a bounded number of runs and leaves the rest for the next", async () => {
  const state = fixture(Array.from({ length: 7 }, (_, index) => pull(["pr-pull"], { number: 100 + index })))
  await sweep(state, { now })
  assert.deepEqual(state.dispatched.map(request => request.inputs.pr_number), ["100", "101", "102", "103", "104"])
})

// What rerun-starved-jobs requires of a run and its jobs before rerunning them.
const starvedCi = (overrides = {}) => ({
  conclusion: "failure", run_attempt: 1, workflow_id: 9, head_branch: "bump-demo-1.0.0",
  repository: { full_name: repository }, head_repository: { full_name: repository }, ...overrides,
})
const unplaced = {
  id: 4, name: "build-formula (macos-26, true)", status: "completed", conclusion: "cancelled", run_attempt: 1,
  runner_id: null, runner_name: null, steps: [],
}
const dependent = {
  id: 5, name: "formula-conclusion", status: "completed", conclusion: "failure", run_attempt: 1,
  runner_id: 7, runner_name: "GitHub Actions 7", steps: [{ name: "Verify formula CI result" }],
}
const notAcquired = [{
  annotation_level: "failure", message: "The job was not acquired by Runner of type hosted even after multiple attempts",
}]
const starvedHead = (options = {}) =>
  fixture([pull(["go"])], { ci: starvedCi(), jobs: [unplaced, dependent], annotations: notAcquired, ...options })
const lateAttempt = attempt => ({
  ci: starvedCi({ run_attempt: attempt }), jobs: [unplaced, dependent].map(job => ({ ...job, run_attempt: attempt })),
})

test("a starved CI run that rerun-starved-jobs never handled is rerun past the grace period", async () => {
  const state = starvedHead()
  const results = await sweep(state, { now })
  assert.equal(state.reruns.length, 1)
  assert.deepEqual(results.map(({ number, action }) => [number, action]), [[15260, "rerun"]])
  assert.match(results[0].reason, /^attempt 1 of CI run \d+ never acquired a runner for: build-formula \(macos-26, true\)$/)
})

for (const [name, options, at = now] of [
  ["its completion event may still be delivered", {}, now - 1],
  ["its immediate reruns starved within the cooldown", lateAttempt(5), FINISHED + LATE_COOLDOWN_MS - 1],
  ["the automatic rerun budget is spent", lateAttempt(8), FINISHED + LATE_COOLDOWN_MS],
  ["a job also failed on a runner", { jobs: [unplaced, { ...dependent, name: "build-formula (ubuntu-24.04)" }] }],
  ["its cancellation was not a runner shortage", { annotations: [] }],
]) {
  test(`a failed CI run is not rerun when ${name}`, async () => {
    const state = starvedHead(options)
    assert.deepEqual(await sweep(state, { now: at }), [])
    assert.deepEqual(state.reruns, [])
  })
}

test("a run whose immediate reruns starved is retried after a cooldown of hours, up to attempt 8", async () => {
  assert.ok(LATE_COOLDOWN_MS >= 2 * 60 * 60 * 1000)
  for (const attempt of [5, 7]) {
    const state = starvedHead(lateAttempt(attempt))
    await sweep(state, { now: FINISHED + LATE_COOLDOWN_MS })
    assert.equal(state.reruns.length, 1, `attempt ${attempt}`)
  }
})

test("a run that starved days ago is still recovered", async () => {
  const state = starvedHead(lateAttempt(5))
  await sweep(state, { now: FINISHED + 10 * 24 * 60 * 60 * 1000 })
  assert.equal(state.reruns.length, 1)
})

test("a starved cask run is rerun by the same policy", async () => {
  const jobs = [{ ...unplaced, name: "codex (macos-26)" }, { ...dependent, name: "cask-conclusion" }]
  const state = starvedHead({ ciPath: CASK_TESTS, jobs })
  assert.deepEqual((await sweep(state, { now })).map(({ action }) => action), ["rerun"])
  assert.equal(state.reruns.length, 1)
})

const macosJob = (overrides = {}) => ({ status: "queued", labels: ["macos-26"], ...overrides })
const activeRun = (jobs, overrides = {}) => run(TESTS, {
  status: "in_progress", conclusion: null, run_started_at: "2026-12-02T17:00:00Z", jobs, ...overrides,
})
const macosBacklog = overrides => [
  activeRun(Array(2).fill(macosJob()), overrides),
  activeRun(Array(2).fill(macosJob({ labels: ["xcode-27"] })), { path: CASK_TESTS, status: "queued", ...overrides }),
]

test("nothing is examined or rerun while macOS jobs of either workflow are backed up", async () => {
  const state = starvedHead({ active: macosBacklog() })
  assert.deepEqual(await sweep(state, { now }), [])
  assert.deepEqual(state.reruns, [])
  assert.ok(!state.calls.includes("run"))
  assert.match(state.messages.join("\n"), /notice: .*4 macOS jobs are waiting for a runner/)
})

test("running macOS jobs, queued Linux jobs and long-stuck runs are not a macOS backlog", async () => {
  for (const active of [
    [activeRun(Array(6).fill(macosJob({ status: "in_progress" })))],
    [activeRun(Array(6).fill(macosJob({ labels: ["ubuntu-24.04"] })))],
    macosBacklog({ run_started_at: "2026-07-13T02:38:25Z" }),
  ]) {
    const state = starvedHead({ active })
    await sweep(state, { now })
    assert.equal(state.reruns.length, 1)
  }
})

test("a sweep stops once its own reruns fill the macOS queue", async () => {
  const state = fixture(openPulls(5), {
    ci: starvedCi(), jobs: [unplaced, { ...unplaced, id: 6, name: "build-formula (macos-15, true)" }, dependent],
    annotations: notAcquired,
  })
  await sweep(state, { now })
  assert.equal(state.reruns.length, 2)
})

test("a fork's failed CI run is never rerun", async () => {
  const state = fixture([pull(["go"], { head: { sha: HEAD, repo: { full_name: "fork/homebrew-tap" } } })],
    { ci: starvedCi(), jobs: [unplaced, dependent], annotations: notAcquired })
  assert.deepEqual(await sweep(state, { now }), [])
  assert.deepEqual(state.reruns, [])
})

test("a dry run reports a starved CI run without rerunning it", async () => {
  const state = starvedHead()
  const results = await sweep(state, { now, dryRun: true })
  assert.deepEqual(state.reruns, [])
  assert.deepEqual(results.map(({ number, action }) => [number, action]), [[15260, "rerun"]])
  assert.match(state.messages.join("\n"), /notice: Attempt 1 of run \d+ not rerun in a dry run/)
})

// Every sweep spends the hourly API budget that formula CI, publish and merge jobs share.
const openPulls = count => Array.from({ length: count }, (_, index) => pull(["go"], {
  number: 200 + index, head: { sha: String(index).padStart(40, "c"), repo: { full_name: repository } },
}))

test("open PRs without pr-pull cost one listing of failed runs per CI workflow, not a call each", async () => {
  const state = fixture(openPulls(30))
  assert.deepEqual(await sweep(state, { now }), [])
  assert.deepEqual(state.calls, ["pulls", "failed runs", "failed runs"])
  assert.deepEqual(state.failureQueries.map(({ workflow_id, event, status, created }) => [workflow_id, event, status, created]),
    ["tests.yml", "cask-tests.yml"].map(path => [path, "pull_request", "failure", ">=2026-11-18T18:01:16.000Z"]))
})

test("one sweep examines a bounded slice of failed CI runs", async () => {
  const realFailure = { ...dependent, name: "build-formula (ubuntu-24.04)" }
  const state = fixture(openPulls(30), { ci: starvedCi(), jobs: [realFailure] })
  assert.deepEqual(await sweep(state, { now }), [])
  assert.deepEqual(state.calls, ["pulls", "failed runs", "failed runs", ...Array(4).fill("active runs"),
    ...Array(5).fill(["run", "jobs"]).flat()])
})

test("successive sweeps reach every failed CI run in the window", async () => {
  const state = fixture(openPulls(12), { ci: starvedCi(), jobs: [{ ...dependent, name: "build-formula (ubuntu-24.04)" }] })
  const examined = new Set()
  const { getWorkflowRun } = state.github.rest.actions
  state.github.rest.actions.getWorkflowRun = request => examined.add(request.run_id) && getWorkflowRun(request)
  for (const minutes of [0, 10, 20]) await sweep(state, { now: now + minutes * 60 * 1000 })
  assert.equal(examined.size, 12)
})

// Workflow concurrency is decided before a job's `if`. A run that entered the group and then skipped
// its sweep would still replace a pending run, losing the recovery that run was about to do.
test("only PR formula CI triggers the sweep, debounced, and every queued run sweeps", () => {
  const workflow = readFileSync(".github/workflows/pr-pull-sweep.yml", "utf8")
  assert.match(workflow,
    /^  workflow_run:.*\n    workflows:\n      - Build and Test Formulae\n    types:\n      - completed\n(?:    #.*\n)*    branches-ignore:\n      - main\n  workflow_dispatch:/m)
  // Only a dry run, which changes nothing, may leave the shared group.
  assert.match(workflow, new RegExp("^concurrency:\\n(?:  #.*\\n)*  group: \\$\\{\\{ inputs\\.dry_run && " +
    "format\\('pr-pull-sweep-dry-run-\\{0\\}', github\\.run_id\\) \\|\\| 'pr-pull-sweep' \\}\\}\\n  cancel-in-progress: false\\n", "m"))
  const job = workflow.split("\n  sweep:\n")[1]
  const condition = job.match(/^(?:    #.*\n)*    if: (.+)\n    runs-on:/)?.[1]
  assert.ok(condition, "the sweep job keeps a single-line condition")
  assert.doesNotMatch(condition, /github\.event/)
  // With one running and one pending run, the pause caps event-driven sweeps at about six an hour.
  assert.match(job, /^    steps:\n(?:      #.*\n)*      - name: .*\n        if: github\.event_name == 'workflow_run'\n        run: sleep 600\n/m)
  assert.match(job, /^    timeout-minutes: 20$/m)
})

// The sweep recognises earlier dispatches only by the title these workflows give them.
for (const [path, title] of Object.entries(DISPATCH_TITLE)) {
  test(`${path} titles its manual dispatches "${title} #<PR>"`, () => {
    const runName = readFileSync(path, "utf8").match(/^run-name: "\$\{\{ (.*) \}\}"$/m)?.[1]
    assert.equal(runName,
      `github.event_name == 'workflow_dispatch' && format('${title} #{0}', inputs.pr_number) || ''`)
  })
}

// A sweep over one green pr-pull PR whose publish run failed, with every attempt's jobs of that run.
const UPLOAD_STEP = "Upload bottles", NOTHING_UPLOADED_STEP = "Fail a publication that uploaded nothing"
function failedPublication(publishJobs) {
  const state = fixture([pull()])
  const { actions } = state.github.rest
  const { paginate } = state.github
  actions.listJobsForWorkflowRun = async () => {}
  state.github.paginate = async (route, params) => {
    if (route === actions.listJobsForWorkflowRun) {
      assert.equal(params.filter, "all")
      return publishJobs
    }
    const found = await paginate(route, params)
    return route === actions.listWorkflowRunsForRepo ? [...found, run(PUBLISH, { conclusion: "failure" })] : found
  }
  return state
}
const publishJob = (...steps) => ({
  status: "completed", conclusion: "failure", steps: steps.map(([name, conclusion]) => ({ name, conclusion })),
})
for (const [name, publishJobs, dispatched] of [
  ["failed before the upload", [publishJob(["Validate PR", "failure"], [UPLOAD_STEP, "skipped"])], 1],
  ["never got a runner", [{ status: "completed", conclusion: "cancelled", steps: [] }], 1],
  ["failed during the upload", [publishJob([UPLOAD_STEP, "failure"])], 0],
  ["failed after the upload", [publishJob([UPLOAD_STEP, "success"], ["Push commits", "skipped"])], 0],
  ["was cancelled during the upload", [publishJob([UPLOAD_STEP, "cancelled"])], 0],
  ["gave up before its first upload", [publishJob([UPLOAD_STEP, "success"], [NOTHING_UPLOADED_STEP, "failure"])], 1],
  ["uploaded and then failed", [publishJob([UPLOAD_STEP, "success"], [NOTHING_UPLOADED_STEP, "skipped"], ["Push commits", "failure"])], 0],
  ["uploaded before an attempt that did not",
    [publishJob([UPLOAD_STEP, "failure"]), publishJob([UPLOAD_STEP, "success"], [NOTHING_UPLOADED_STEP, "failure"])], 0],
  ["uploaded in an earlier attempt",
    [publishJob([UPLOAD_STEP, "success"]), publishJob(["Validate PR", "failure"], [UPLOAD_STEP, "skipped"])], 0],
  ["has no job record", [], 0],
]) {
  test(`a publication that ${name} is ${dispatched ? "retried once as a first publication" : "left for a maintainer"}`, async () => {
    const state = failedPublication(publishJobs)
    const results = await sweep(state, { now: FINISHED + RETRY_COOLDOWN_MS })
    assert.deepEqual(results.map(({ action }) => action), [dispatched ? "dispatch" : "attention"])
    assert.deepEqual(state.dispatched.map(({ workflow_id, inputs }) => [workflow_id, inputs]),
      dispatched ? [["publish.yml", { pr_number: "15260", repair: "false" }]] : [])
  })
}

// caps-log #16664: both CI runs on its published head were cancelled, and only the second was rerun. The merge
// failed for two hours, with a green run on the head, until someone reran the first one too.
const cancelled = (overrides = {}) => run(TESTS, {
  id: 51982893784, conclusion: "cancelled", run_attempt: 1,
  created_at: "2026-12-02T14:00:00Z", updated_at: "2026-12-02T14:10:00Z", ...overrides,
})
const bottled = overrides => decide({ labels: publishedLabels, published: true, ...overrides })

test("a cancelled run on a published head is rerun even after a later run passed", () => {
  const result = bottled({ runs: [cancelled(), run(TESTS)] })
  assert.deepEqual([result.action, result.run.id], ["rerun", 51982893784])
  const both = bottled({ runs: [run(TESTS, { conclusion: "cancelled", run_attempt: 1 }), cancelled({ created_at: "2026-12-02T13:00:00Z", id: 1 })] })
  assert.equal(both.run.id, 1)
  // Another workflow's cancelled check blocks the merge gate too.
  assert.equal(bottled({ runs: [cancelled({ path: ".github/workflows/triage.yml" }), run(TESTS)] }).action, "rerun")
  // Once rerun, the head goes back to the merge.
  assert.equal(bottled({ runs: [cancelled({ conclusion: "success", run_attempt: 2 }), run(TESTS)] }).workflow, "formula-merge.yml")
})

test("a cancelled run is left alone while its workflow still runs, or when nothing is blocked by it", () => {
  const live = { status: "in_progress", conclusion: null }
  assert.equal(bottled({ runs: [cancelled(), run(TESTS, live)] }).action, "none")
  assert.notEqual(bottled({ runs: [cancelled(), cancelled({ id: 2, ...live }), run(TESTS)] }).action, "rerun")
  assert.notEqual(bottled({ runs: [cancelled({ head_sha: OLD }), run(TESTS)] }).action, "rerun")
  assert.notEqual(bottled({ runs: [cancelled({ path: MERGE, event: "pull_request_target" }), run(TESTS)] }).action, "rerun")
  // A source head without bottles was usually cancelled on purpose, and an older run's builds need no repeat.
  assert.notEqual(decide({ runs: [cancelled({ created_at: "2026-12-02T15:00:00Z" })] }).action, "rerun")
  const noBottles = ["pr-pull", "CI-no-bottles"]
  assert.equal(decide({ labels: noBottles, runs: [cancelled(), run(TESTS)] }).workflow, "formula-merge.yml")
  assert.equal(decide({ labels: noBottles, runs: [cancelled({ created_at: "2026-12-02T15:00:00Z" }), run(TESTS)] }).action, "rerun")
  assert.equal(bottled({ labels: [...publishedLabels, "in progress"], runs: [cancelled(), run(TESTS)] }).action, "none")
})

test("a held no-bottles PR keeps its builds cancelled, a published head held for review gets its short check", () => {
  const runs = [cancelled({ created_at: "2026-12-02T15:00:00Z" })]
  const labels = ["pr-pull", "CI-no-bottles", "CI-hold-published-head"]
  assert.equal(decide({ labels: [...labels, "in progress"], runs }).action, "none")
  assert.equal(decide({ labels, runs }).action, "rerun")
  assert.equal(bottled({ labels: [...publishedLabels, "CI-hold-published-head", "in progress"], runs }).action, "rerun")
})

test("a run that keeps being cancelled, or is too old to rerun, is reported", () => {
  assert.equal(bottled({ runs: [cancelled({ run_attempt: 2 }), run(TESTS)] }).action, "rerun")
  for (const [overrides, at] of [[{ run_attempt: 3 }, now], [{}, FINISHED + 15 * 24 * 60 * 60 * 1000]]) {
    const result = bottled({ runs: [cancelled(overrides), run(TESTS)], at })
    assert.equal(result.action, "attention")
    assert.match(result.reason, /required CI run 51982893784 was cancelled/)
  }
})

test("the sweep reruns the whole cancelled run, unless it was rerun since or this is a dry run", async () => {
  for (const [live, dryRun, reruns] of [[{}, false, 1], [{}, true, 0], [{ run_attempt: 2 }, false, 0],
    [{ run_attempt: 2, status: "queued", conclusion: null }, false, 0]]) {
    const state = fixture([pull(publishedLabels)], { statuses: [
      { context: "homebrew-tap/published-bottle-head", state: "success", creator: { login: "github-actions[bot]" } },
    ] })
    const { actions } = state.github.rest
    const { paginate } = state.github
    state.github.paginate = async (route, params) => {
      const found = await paginate(route, params)
      return route === actions.listWorkflowRunsForRepo ? [cancelled(), ...found] : found
    }
    const rerun = []
    actions.getWorkflowRun = async ({ run_id }) => ({ data: cancelled({ id: run_id, ...live }) })
    actions.reRunWorkflow = async ({ run_id }) => { rerun.push(run_id) }
    await sweep(state, { now, dryRun })
    assert.deepEqual(rerun, Array(reruns).fill(51982893784), JSON.stringify({ live, dryRun }))
    assert.deepEqual(state.dispatched, [])
  }
})

test("the sweep looks for the upload step publish.yml really has", () => {
  const steps = readFileSync(PUBLISH, "utf8").split(`      - name: ${UPLOAD_STEP}\n`)
  assert.equal(steps.length, 2)
  assert.match(steps[1], new RegExp(`\\n      - name: ${NOTHING_UPLOADED_STEP}\\n        if: steps\\.pr-upload\\.outputs\\.nothing_uploaded == 'true'\\n`))
  // Nothing before it may push, label, set a status or upload while publishing.
  const publishing = steps[0].split("      - name: Set up Homebrew\n")[1]
  assert.doesNotMatch(publishing, /brew pr-upload|git push|git-try-push|gh pr edit|--method POST/)
})
