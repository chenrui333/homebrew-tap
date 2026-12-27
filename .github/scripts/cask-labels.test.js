const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

const workflow = readFileSync(join(__dirname, "../workflows/cask-tests.yml"), "utf8")
const script = workflow.split("      - name: Generate CI matrix\n")[1].split("\n      - name:")[0]
  .split("        run: |\n")[1].replace(/^ {10}/gm, "").replace(/\$\{\{.*?\}\}/g, "")
const PULL = "https://api.github.com/repos/chenrui333/homebrew-tap/pulls/7"

// Runs the workflow's own step. labels are the PR's current ones, null when GitHub does not answer.
function generate(t, labels, event = "pull_request") {
  const cwd = mkdtempSync(join(tmpdir(), "cask-labels-"))
  t.after(() => rmSync(cwd, { recursive: true, force: true }))
  // The event was recorded before any label was added.
  writeFileSync(join(cwd, "event.json"), JSON.stringify({ pull_request: { labels: [] } }))
  writeFileSync(join(cwd, "calls"), "")
  writeFileSync(join(cwd, "gh"), `#!/usr/bin/env node
const labels = ${JSON.stringify(labels)}
if (!labels || process.argv[2] !== "api" || process.argv[3] !== ${JSON.stringify(PULL)}) process.exit(1)
for (const name of labels) console.log(name)
`, { mode: 0o755 })
  writeFileSync(join(cwd, "brew"), '#!/bin/sh\necho "$@" >> calls\n', { mode: 0o755 })
  const result = spawnSync("bash", ["-e", "-c", script], {
    cwd, encoding: "utf8", timeout: 20_000,
    env: { ...process.env, PATH: `${cwd}:${process.env.PATH}`, GITHUB_EVENT_NAME: event,
      GITHUB_EVENT_PATH: join(cwd, "event.json"), PULL_REQUEST_URL: event === "pull_request" ? PULL : "", INPUT_CASKS: "demo" },
  })
  return { status: result.status, calls: readFileSync(join(cwd, "calls"), "utf8").trim() }
}

test("CI-syntax-only applies to a cask PR although it was added after the event was recorded", t => {
  assert.deepEqual(generate(t, ["macos-only", "CI-syntax-only"]), { status: 0, calls: "generate-cask-ci-matrix --syntax-only" })
})

test("a cask PR without that exact label gets its cask jobs, whose other labels brew reads itself", t => {
  for (const labels of [[], ["ci-skip-livecheck"], ["not CI-syntax-only"]]) {
    assert.deepEqual(generate(t, labels), { status: 0, calls: `generate-cask-ci-matrix --url ${PULL}` })
  }
})

test("unreadable labels fail the job instead of guessing", t => {
  const { status, calls } = generate(t, null)
  assert.notEqual(status, 0)
  assert.equal(calls, "")
})

test("pushes and merge groups read no labels", t => {
  for (const event of ["push", "merge_group"]) {
    assert.deepEqual(generate(t, null, event), { status: 0, calls: "generate-cask-ci-matrix --syntax-only" })
  }
})
