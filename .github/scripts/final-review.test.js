const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")
const { CLEAR, HOLD_LABEL, REVIEW_CONTEXT, finalReview } = require("./final-review")

const repository = "chenrui333/homebrew-tap"
const labeled = (name, created_at) => ({ event: "labeled", label: { name }, created_at })
const unlabeled = (name, created_at) => ({ event: "unlabeled", label: { name }, created_at })
const owner = { login: "chenrui333", type: "User" }
const review = (created_at, overrides = {}) =>
  ({ context: REVIEW_CONTEXT, state: "success", creator: owner, created_at, ...overrides })

// statuses maps a commit to its statuses, newest first, as GitHub returns them.
function decide(events, { statuses = {}, sha = "head", requireAll = false } = {}) {
  const reads = []
  const read = async path => {
    reads.push(path)
    return path === `repos/${repository}/issues/7/events` ? events
      : statuses[path.match(/^repos\/chenrui333\/homebrew-tap\/commits\/(\w+)\/statuses$/)[1]] ?? []
  }
  return finalReview({ read, repository, number: 7, sha, requireAll }).then(verdict => ({ verdict, reads }))
}
const verdict = (...args) => decide(...args).then(result => result.verdict)
const heldPr = [labeled(HOLD_LABEL, "2026-12-26T10:00:00Z"), labeled("pr-pull", "2026-12-26T11:00:00Z"),
  labeled("in progress", "2026-12-26T12:00:00Z")]

test("#16720: a hold removed before publication still requires a review of the published head", async () => {
  const events = [
    labeled("CI-no-fail-fast", "2026-12-26T23:41:10Z"), labeled(HOLD_LABEL, "2026-12-26T23:42:34Z"),
    unlabeled(HOLD_LABEL, "2026-12-26T23:46:16Z"), labeled("pr-pull", "2026-12-27T01:47:36Z"),
    labeled("CI-published-bottle-commits", "2026-12-27T01:52:57Z"),
  ]
  assert.match(await verdict(events), /needs a successful homebrew-tap\/final-review status from chenrui333/)
  assert.equal(await verdict(events, { statuses: { head: [review("2026-12-27T01:55:00Z")] } }), CLEAR)
})

test("#16722 and #16725: a bump that was never held merges alone unless the owner opts in", async () => {
  const events = [labeled("CI-no-fail-fast", "2026-12-26T23:43:07Z"), labeled("pr-pull", "2026-12-27T00:45:36Z"),
    labeled("CI-published-bottle-commits", "2026-12-27T00:49:42Z")]
  const { verdict: routine, reads } = await decide(events)
  assert.equal(routine, CLEAR)
  assert.equal(reads.length, 1)
  assert.notEqual(await verdict(events, { requireAll: true }), CLEAR)
  assert.equal(await verdict(events, { requireAll: true, statuses: { head: [review("2026-12-27T00:50:00Z")] } }), CLEAR)
})

test("#16370: a review covers one commit, whatever was pushed or unlabeled before or after it", async () => {
  const events = [
    labeled(HOLD_LABEL, "2026-12-25T12:34:56Z"), labeled("in progress", "2026-12-25T12:47:18Z"),
    unlabeled("in progress", "2026-12-25T20:17:29Z"), labeled("pr-pull", "2026-12-25T22:41:01Z"),
    labeled("in progress", "2026-12-25T22:45:59Z"), unlabeled(HOLD_LABEL, "2026-12-25T22:52:33Z"),
    unlabeled("in progress", "2026-12-25T22:52:34Z"),
  ]
  const statuses = { "9504331d": [review("2026-12-25T23:00:00Z")] }
  assert.equal(await verdict(events, { statuses, sha: "9504331d" }), CLEAR)
  assert.notEqual(await verdict(events, { statuses, sha: "97a3becd" }), CLEAR)
  assert.equal(await verdict(events, { statuses: { "97a3becd": [review("2026-12-25T22:50:00Z")] }, sha: "97a3becd" }), CLEAR)
})

test("a hold added after the review voids it", async () => {
  const statuses = { head: [review("2026-12-26T13:00:00Z")] }
  assert.equal(await verdict(heldPr, { statuses }), CLEAR)
  for (const name of [HOLD_LABEL, "in progress"]) {
    const events = [...heldPr, labeled(name, "2026-12-26T13:00:01Z"), unlabeled(name, "2026-12-26T14:00:00Z")]
    assert.match(await verdict(events, { statuses }), /held again/)
  }
})

test("only the owner's newest status is a review", async () => {
  const at = "2026-12-26T13:00:00Z"
  const bot = { login: "github-actions[bot]", type: "Bot" }
  for (const statuses of [
    [review(at, { creator: bot })], [review(at, { creator: { login: "someone", type: "User" } })],
    [review(at, { creator: null })], [review(at, { context: "homebrew-tap/published-bottle-head" })],
    [review(at, { state: "failure" }), review(at)], [review(at, { state: "pending" }), review(at)],
    [review("not a date")],
  ]) assert.notEqual(await verdict(heldPr, { statuses: { head: statuses } }), CLEAR)
  // The request final-review.yml repeats for a head cannot withdraw the owner's review of it.
  assert.equal(await verdict(heldPr, { statuses: { head: [review(at, { state: "pending", creator: bot }), review(at)] } }), CLEAR)
})

test("an unreadable or incomplete history is not a clearance", async () => {
  await assert.rejects(finalReview({ read: async () => { throw new Error("HTTP 502") }, repository, number: 7, sha: "head" }), /502/)
  await assert.rejects(finalReview({ read: async path => { if (path.endsWith("/statuses")) throw new Error("HTTP 403"); return heldPr },
    repository, number: 7, sha: "head" }), /403/)
  assert.match(await verdict([labeled("CI-no-fail-fast", "2026-12-26T10:00:00Z")]), /incomplete/)
})

test("the repository variable opts in with any value but false", async () => {
  const events = [labeled("pr-pull", "2026-12-26T11:00:00Z")]
  const saved = process.env.REQUIRE_FINAL_REVIEW
  try {
    for (const [value, clear] of [["", true], ["false", true], ["true", false], ["yes", false]]) {
      process.env.REQUIRE_FINAL_REVIEW = value
      const result = await finalReview({ read: async path => path.endsWith("/events") ? events : [], repository, number: 7, sha: "head" })
      assert.equal(result === CLEAR, clear, value)
    }
  } finally {
    if (saved === undefined) delete process.env.REQUIRE_FINAL_REVIEW
    else process.env.REQUIRE_FINAL_REVIEW = saved
  }
  for (const [file, uses] of [["formula-merge.yml", 1], ["publish-cask.yml", 1], ["pr-pull-sweep.yml", 1]]) {
    const source = readFileSync(join(__dirname, "../workflows", file), "utf8")
    assert.equal(source.split("REQUIRE_FINAL_REVIEW: ${{ vars.REQUIRE_FINAL_REVIEW }}").length - 1, uses, file)
  }
})

test("#16343: every new head of a workflow change starts with a pending review", t => {
  const workflow = readFileSync(join(__dirname, "../workflows/final-review.yml"), "utf8")
  assert.match(workflow, /^    types:\n      - opened\n      - synchronize\n    paths:\n      - \.github\/\*\*\n/m)
  assert.match(workflow, /^    if: .*github\.event\.pull_request\.user\.type != 'Bot'$/m)
  const cwd = mkdtempSync(join(tmpdir(), "final-review-"))
  t.after(() => rmSync(cwd, { recursive: true, force: true }))
  writeFileSync(join(cwd, "gh"), '#!/bin/sh\nprintf "%s\\n" "$@" > request\n', { mode: 0o755 })
  const sha = "d8ac6e83e9ff2fae9f2cd5ab85c6fdb87f7cee0d"
  const result = spawnSync("bash", ["-e", "-c", workflow.split("        run: |\n")[1]], {
    cwd, encoding: "utf8", env: { ...process.env, PATH: `${cwd}:${process.env.PATH}`, GITHUB_REPOSITORY: repository, HEAD_SHA: sha },
  })
  assert.equal(result.status, 0, result.stderr)
  const request = readFileSync(join(cwd, "request"), "utf8")
  for (const argument of [`repos/${repository}/statuses/${sha}`, "state=pending", `context=${REVIEW_CONTEXT}`]) {
    assert.ok(request.split("\n").includes(argument), argument)
  }
})

test("no workflow grants the review it checks", () => {
  // Workflows that use the maintainer token are the owner to GitHub, so only this keeps them honest.
  const directory = join(__dirname, "../workflows")
  const writers = readdirSync(directory).filter(name => readFileSync(join(directory, name), "utf8").includes(REVIEW_CONTEXT))
  assert.deepEqual(writers, ["final-review.yml"])
})
