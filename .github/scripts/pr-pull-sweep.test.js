const assert = require("node:assert/strict")
const { readFileSync } = require("node:fs")
const test = require("node:test")
const { DISPATCH_TITLE, GRACE_MS, classify, sweep } = require("./pr-pull-sweep")

const repository = "chenrui333/homebrew-tap"
const HEAD = "a".repeat(40), OLD = "b".repeat(40)
const TESTS = ".github/workflows/tests.yml"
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
  event: path === TESTS ? "pull_request" : "pull_request_target", display_title: "cargo-readme 3.4.2",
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

test("a failed publish run needs a maintainer instead of another automatic attempt", () => {
  const failed = run(PUBLISH, { conclusion: "failure" })
  const result = decide({ runs: [run(TESTS), failed] })
  assert.equal(result.action, "attention")
  assert.match(result.reason, new RegExp(`run ${failed.id} ended failure`))
})

test("a head is re-dispatched once: the earlier dispatch for this PR is the attempt", () => {
  assert.equal(decide({ dispatches: [dispatch(PUBLISH, { conclusion: "failure" })] }).action, "attention")
  assert.equal(decide({ dispatches: [dispatch(PUBLISH, { status: "queued", conclusion: null })] }).action, "none")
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

function fixture(pulls, { statuses = [], testsStarted = {}, dispatches = [] } = {}) {
  const list = async () => {}, listWorkflowRunsForRepo = async () => {}, listWorkflowRuns = async () => {}
  const dispatched = [], messages = [], dispatchQueries = []
  const github = {
    paginate: async (route, params) => {
      if (route === list) return pulls
      if (route === listWorkflowRunsForRepo) {
        return [run(TESTS, { head_sha: params.head_sha, created_at: testsStarted[params.head_sha] ?? "2026-12-02T14:01:25Z" })]
      }
      if (route === listWorkflowRuns) {
        dispatchQueries.push(params)
        return dispatches.filter(({ path }) => path.endsWith(`/${params.workflow_id}`))
      }
      throw new Error("Unexpected pagination")
    },
    rest: {
      pulls: { list },
      repos: { listCommitStatusesForRef: async () => ({ data: statuses }) },
      actions: {
        listWorkflowRunsForRepo, listWorkflowRuns,
        createWorkflowDispatch: async request => { dispatched.push(request) },
      },
    },
  }
  const log = level => message => messages.push(`${level}: ${message}`)
  const core = { info: log("info"), notice: log("notice"), warning: log("warning") }
  const context = { repo: { owner: "chenrui333", repo: "homebrew-tap" } }
  return { github, context, core, dispatched, messages, dispatchQueries }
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

// The sweep recognises earlier dispatches only by the title these workflows give them.
for (const [path, title] of Object.entries(DISPATCH_TITLE)) {
  test(`${path} titles its manual dispatches "${title} #<PR>"`, () => {
    const runName = readFileSync(path, "utf8").match(/^run-name: "\$\{\{ (.*) \}\}"$/m)?.[1]
    assert.equal(runName,
      `github.event_name == 'workflow_dispatch' && format('${title} #{0}', inputs.pr_number) || ''`)
  })
}
