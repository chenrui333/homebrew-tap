const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

const workflow = readFileSync(join(__dirname, "../workflows/formula-merge.yml"), "utf8")
const step = name => workflow.split(`      - name: ${name}\n`)[1].split("\n      - name:")[0]
const WAIT = "Wait for successful checks on the published head"
const HEAD = "a".repeat(40)

const FORMULAE = "Build and Test Formulae"
const check = (name, bucket, workflow = FORMULAE) => ({ name, bucket, workflow, state: bucket })
const ci = bucket => [check("tap-syntax", "pass"), check("formula-conclusion", bucket)]
const green = [...ci("pass"), check("Spell Check", "pass", "Triage tasks"), check("merge", "pending", "brew formula-merge")]

// Runs the workflow's own step. Each entry of answers is one reading of the checks, null an API failure.
function wait(t, answers, { event = "pull_request_target", heads = [HEAD] } = {}) {
  const directory = mkdtempSync(join(tmpdir(), "merge-wait-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const file = name => join(directory, name)
  writeFileSync(file("state.json"), JSON.stringify({ answers, heads }))
  for (const name of ["output", "sleeps", "edits"]) writeFileSync(file(name), "")
  writeFileSync(file("gh"), `#!/usr/bin/env node
const fs = require("node:fs")
const file = ${JSON.stringify(file("state.json"))}
const state = JSON.parse(fs.readFileSync(file))
const next = key => {
  const value = state[key].length > 1 ? state[key].shift() : state[key][0]
  fs.writeFileSync(file, JSON.stringify(state))
  return value
}
const args = process.argv.slice(2)
if (args[0] === "pr" && args[1] === "edit") fs.appendFileSync(${JSON.stringify(file("edits"))}, args.at(-1) + "\\n")
else if (args[0] === "pr") {
  const checks = next("answers")
  if (!checks) process.exit(1)
  console.log(JSON.stringify(checks))
  if (checks.some(({ bucket }) => bucket === "pending")) process.exit(8)
} else if (args.at(-1) === ".head.sha") {
  const head = next("heads")
  if (!head) process.exit(1)
  console.log(head)
}`, { mode: 0o755 })
  writeFileSync(file("sleep"), `#!/bin/bash\necho "$1" >> "${file("sleeps")}"\n`, { mode: 0o755 })
  const script = step(WAIT).split("        run: |\n")[1].replace(/^ {10}/gm, "")
  const result = spawnSync("bash", ["--noprofile", "--norc", "-e", "-c", script], {
    encoding: "utf8", timeout: 20_000,
    env: {
      ...process.env, PATH: `${directory}:${process.env.PATH}`, GITHUB_OUTPUT: file("output"), GITHUB_EVENT_NAME: event,
      GITHUB_REPOSITORY: "chenrui333/homebrew-tap", PR_NUMBER: "7", EXPECTED_HEAD_SHA: HEAD,
    },
  })
  const lines = name => readFileSync(file(name), "utf8").trim().split("\n").filter(Boolean)
  return { ...result, output: lines("output"), sleeps: lines("sleeps"), edits: lines("edits") }
}

test("a PR event leaves unfinished formula CI to the run its completion starts", t => {
  for (const checks of [ci("pending"), [], [...green, check("label-pr", "pending")]]) {
    const result = wait(t, [checks])
    assert.equal(result.status, 0, result.stderr)
    assert.deepEqual([result.output, result.sleeps, result.edits], [["ci_pending=true"], [], []])
  }
})

test("later steps do not merge after formula CI was left unfinished", () => {
  assert.match(step("Verify uploaded first-publish manifest with registry credentials"),
    /^        if: steps\.validate\.outputs\.eligible == 'true' && steps\.checks\.outputs\.ci_pending != 'true'$/m)
  assert.match(step("Merge formula PR with a merge commit"), /^        if: .*steps\.bottle-access\.outputs\.available == 'true'$/m)
  // The run that takes over exists only while completed formula CI triggers this workflow.
  assert.match(workflow, /^  workflow_run:\n    workflows:\n      - Build and Test Formulae\n/m)
})

test("other pending checks are still waited for, on every event", t => {
  const spelling = [...ci("pass"), check("Spell Check", "pending", "Triage tasks")]
  for (const event of ["pull_request_target", "workflow_run", "workflow_dispatch"]) {
    const result = wait(t, [spelling, green], { event })
    assert.equal(result.status, 0, result.stderr)
    assert.deepEqual([result.output, result.sleeps], [[], ["30"]])
  }
})

test("a CI completion or a dispatch waits for formula CI, so a lagging API cannot lose the merge", t => {
  for (const event of ["workflow_run", "workflow_dispatch"]) {
    const result = wait(t, [ci("pending"), green], { event })
    assert.equal(result.status, 0, result.stderr)
    assert.deepEqual([result.output, result.sleeps], [[], ["30"]])
  }
})

test("an unanswered read is repeated instead of failing the merge", t => {
  const result = wait(t, [null, green], { heads: [null, HEAD] })
  assert.equal(result.status, 0, result.stderr)
  assert.deepEqual([result.output, result.sleeps], [[], ["30", "30"]])
})

test("failed checks still fail at once", t => {
  const result = wait(t, [[...ci("fail"), check("Spell Check", "pending", "Triage tasks")]])
  assert.equal(result.status, 1)
  assert.deepEqual(result.sleeps, [])
})
