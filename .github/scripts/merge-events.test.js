const assert = require("node:assert/strict")
const { readFileSync } = require("node:fs")
const { join } = require("node:path")
const test = require("node:test")

const repository = "chenrui333/homebrew-tap"
const formulaMerge = readFileSync(join(__dirname, "../workflows/formula-merge.yml"), "utf8")
const caskMerge = readFileSync(join(__dirname, "../workflows/publish-cask.yml"), "utf8")

// Evaluates one of the workflows' own expressions; a missing payload field is null, as in Actions.
function evaluate(expression, { event_name, event }, needs = "skipped") {
  const github = { event_name, event, repository, run_id: 42 }
  const get = path => path.split(".").reduce((value, key) =>
    key === "*" ? value : Array.isArray(value) ? value.map(item => item[key]) : value?.[key] ?? null, github)
  const source = expression
    .replace(/github\.event\.workflow_run\.pull_requests\[0\]\.number|inputs\.pr_number/g, "null")
    .replace(/needs\.cancel-stale-auto-merge\.result/g, "needs")
    .replace(/github\.((?:[\w-]+|\*)(?:\.(?:[\w-]+|\*))*)/g, 'get("$1")')
  return new Function("get", "needs", "contains", "fromJSON", "format", "cancelled", `return (${source})`)(
    get, needs, (list, item) => (list ?? []).includes(item), JSON.parse,
    (template, value) => template.replace("{0}", value), () => false)
}

const condition = (workflow, job) => workflow.split(`\n  ${job}:\n`)[1].match(/^    if: [|>]-?\n((?: {6,}.*\n)+)/m)[1]
const group = formulaMerge.match(/^  group: >-\n    \$\{\{\n([\s\S]*?)\n    \}\}/m)[1]

// Which formula-merge jobs take a runner, checked against the group the run enters.
function formulaJobs(event) {
  const cancel = Boolean(evaluate(condition(formulaMerge, "cancel-stale-auto-merge"), event))
  const merge = Boolean(evaluate(condition(formulaMerge, "merge"), event, cancel ? "success" : "skipped"))
  // A run without a job would replace the shared group's pending run; one with a job must queue there.
  assert.equal(evaluate(group, event), cancel || merge ? "formula-merge-bump-demo-1.0" : "formula-merge-skip-42")
  return [...(cancel ? ["cancel"] : []), ...(merge ? ["merge"] : [])]
}
const caskRuns = event => Boolean(evaluate(condition(caskMerge, "cask-merge"), event))

const pullEvent = (action, labels, { label, ...overrides } = {}) => ({
  event_name: "pull_request_target",
  event: {
    action, label: label && { name: label },
    pull_request: {
      state: "open", draft: false, auto_merge: null, base: { ref: "main" }, user: { type: "User" },
      head: { ref: "bump-demo-1.0", repo: { full_name: repository } }, labels: labels.map(name => ({ name })), ...overrides,
    },
  },
})
const FORMULAE = "Build and Test Formulae", CASKS = "Build and Test Casks", TRIAGE = "Triage tasks"
const runEvent = (name, overrides = {}) => ({
  event_name: "workflow_run",
  event: { workflow_run: {
    name, event: "pull_request", conclusion: "success", run_attempt: 1, head_branch: "bump-demo-1.0",
    head_repository: { full_name: repository }, ...overrides,
  } },
})
const published = ["pr-pull", "CI-published-bottle-commits"]
const noBottles = ["pr-pull", "CI-no-bottles"]

for (const [name, event] of [
  ["the published label arrives", pullEvent("labeled", published, { label: "CI-published-bottle-commits" })],
  ["pr-pull reaches a no-bottles PR", pullEvent("labeled", noBottles, { label: "pr-pull" })],
  ["an eligible PR gets a new head", pullEvent("synchronize", published)],
  ["a hold is removed", pullEvent("unlabeled", published, { label: "in progress" })],
  ["the final published-head hold is removed", pullEvent("unlabeled", published, { label: "CI-hold-published-head" })],
  ["the hold of a no-bottles PR is removed", pullEvent("unlabeled", noBottles, { label: "CI-hold-published-head" })],
  ["an eligible draft becomes ready", pullEvent("ready_for_review", published)],
  ["an eligible PR is reopened", pullEvent("reopened", published)],
  ["an eligible PR is retargeted to main", pullEvent("edited", published)],
  ["formula CI passes", runEvent(FORMULAE)],
  ["repeated formula CI passes", runEvent(FORMULAE, { run_attempt: 3 })],
  ["a repeated spell check passes", runEvent(TRIAGE, { run_attempt: 2 })],
]) {
  test(`formula-merge runs when ${name}`, () => assert.deepEqual(formulaJobs(event), ["merge"]))
}

for (const [name, event] of [
  ["a new PR gets its first labels", pullEvent("labeled", ["CI-no-fail-fast"], { label: "CI-no-fail-fast" })],
  ["a PR without pr-pull changes", pullEvent("synchronize", ["CI-no-bottles"])],
  ["pr-pull starts a publication", pullEvent("labeled", ["pr-pull"], { label: "pr-pull" })],
  ["a held PR is labeled", pullEvent("labeled", [...published, "in progress"], { label: "in progress" })],
  ["only in progress was removed", pullEvent("unlabeled", [...published, "CI-hold-published-head"], { label: "in progress" })],
  ["a held no-bottles PR changes", pullEvent("synchronize", [...noBottles, "CI-hold-published-head"])],
  ["an eligible PR becomes a draft", pullEvent("converted_to_draft", published, { draft: true })],
  ["a merged PR is labeled", pullEvent("labeled", published, { state: "closed" })],
  ["a fork is labeled", pullEvent("labeled", published, { head: { ref: "bump-demo-1.0", repo: { full_name: "fork/homebrew-tap" } } })],
  ["a fork was deleted", pullEvent("labeled", published, { head: { ref: "bump-demo-1.0", repo: null } })],
  ["another base branch is targeted", pullEvent("synchronize", published, { base: { ref: "release" } })],
  ["the first spell check passes", runEvent(TRIAGE)],
  ["formula CI fails", runEvent(FORMULAE, { conclusion: "failure" })],
  ["formula CI is cancelled by a new head", runEvent(FORMULAE, { conclusion: "cancelled" })],
  ["triage of the target event finishes", runEvent(TRIAGE, { event: "pull_request_target", run_attempt: 2 })],
  ["a merge group finishes", runEvent(FORMULAE, { event: "merge_group" })],
  ["a fork's CI passes", runEvent(FORMULAE, { head_repository: { full_name: "fork/homebrew-tap" } })],
]) {
  test(`formula-merge takes no runner when ${name}`, () => assert.deepEqual(formulaJobs(event), []))
}

test("a change to a PR with auto-merge on always disables it", () => {
  const auto_merge = { merge_method: "merge" }
  for (const action of ["synchronize", "unlabeled", "converted_to_draft", "edited"]) {
    assert.deepEqual(formulaJobs(pullEvent(action, [], { auto_merge })), ["cancel"], action)
  }
  assert.deepEqual(formulaJobs(pullEvent("labeled", [...published, "in progress"], { label: "in progress", auto_merge })), ["cancel"])
  for (const label of ["CI-hold-published-head", "CI-published-bottle-commits"]) {
    assert.deepEqual(formulaJobs(pullEvent("labeled", [...published, "CI-hold-published-head"], { label, auto_merge })), ["cancel"])
  }
  assert.deepEqual(formulaJobs(pullEvent("synchronize", published, { auto_merge })), ["cancel", "merge"])
  assert.deepEqual(formulaJobs(pullEvent("labeled", ["go"], { label: "go", auto_merge })), [])
})

test("a manual formula-merge dispatch always runs", () => {
  const event = { event_name: "workflow_dispatch", event: {} }
  assert.equal(Boolean(evaluate(condition(formulaMerge, "merge"), event)), true)
  assert.equal(evaluate(group, event), "formula-merge-42")
})

test("cask-merge runs for cask CI and a repeated spell check, not for every triage", () => {
  assert.equal(caskRuns(runEvent(CASKS)), true)
  assert.equal(caskRuns(runEvent(TRIAGE, { run_attempt: 2 })), true)
  assert.equal(caskRuns(runEvent(TRIAGE)), false)
  assert.equal(caskRuns(runEvent(CASKS, { conclusion: "failure" })), false)
  assert.equal(caskRuns(pullEvent("labeled", ["pr-cask-merge"], { label: "pr-cask-merge" })), true)
  assert.equal(caskRuns(pullEvent("synchronize", ["pr-cask-merge"])), true)
  for (const label of ["in progress", "CI-hold-published-head"]) {
    assert.equal(caskRuns(pullEvent("unlabeled", ["pr-cask-merge"], { label })), true, label)
  }
  assert.equal(caskRuns({ event_name: "workflow_dispatch", event: {} }), true)
})

// The conditions name the workflows whose completion they wait for.
test("the workflow names in the conditions exist", () => {
  for (const [path, name] of [["tests.yml", FORMULAE], ["cask-tests.yml", CASKS], ["triage.yml", TRIAGE]]) {
    assert.match(readFileSync(join(__dirname, "../workflows", path), "utf8"), new RegExp(`^name: ${name}$`, "m"))
  }
})
