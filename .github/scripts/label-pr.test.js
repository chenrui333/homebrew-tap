const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

const workflow = readFileSync(join(__dirname, "../workflows/tests.yml"), "utf8")
const script = workflow.split("      - name: Label the PR with 'pr-pull'\n")[1]
  .split("\n      - name:")[0].split("        run: |\n")[1].replace(/^ {10}/gm, "")
const head = "a".repeat(40)
const repository = "chenrui333/homebrew-tap"

// Change the live PR between operations, including the two halves of a label refresh.
function label(t, { labels = ["pr-pull"], sha = head, draft = false, afterDownload, afterRemoval, failAdd, artifacts = "bottles_linux" } = {}) {
  const cwd = mkdtempSync(join(tmpdir(), "label-pr-"))
  t.after(() => rmSync(cwd, { recursive: true, force: true }))
  writeFileSync(join(cwd, "edits"), "")
  writeFileSync(join(cwd, "state"), JSON.stringify({ labels, sha, afterDownload, afterRemoval, failAdd, artifacts }))
  writeFileSync(join(cwd, "sleep"), "#!/bin/bash\nexit 0\n", { mode: 0o755 })
  writeFileSync(join(cwd, "gh"), `#!/usr/bin/env node
const fs = require("node:fs")
const state = JSON.parse(fs.readFileSync("state"))
const args = process.argv.slice(2)
if (args.includes("repos/${repository}/pulls/1")) {
  console.log(JSON.stringify({ state: "open", draft: ${draft}, base: { ref: "main" },
    head: { sha: state.sha, repo: { full_name: "${repository}" } }, labels: state.labels.map(name => ({ name })) }))
} else if (args.includes("repos/${repository}/actions/runs/2/artifacts")) {
  if (state.artifacts === null) process.exit(1)
  console.log(state.artifacts)
} else if (args[1] === "download") {
  fs.writeFileSync(args[args.indexOf("--dir") + 1] + "/foo.bottle.json", "{}")
  Object.assign(state, state.afterDownload)
} else if (args[1] === "edit") {
  fs.appendFileSync("edits", args.slice(-2).join(" ") + "\\n")
  if (args.includes("--remove-label")) {
    state.labels = state.labels.filter(name => name !== "pr-pull")
    Object.assign(state, state.afterRemoval)
  } else if (state.failAdd) {
    state.labels.push("in progress")
    process.exitCode = 1
  }
} else process.exit(2)
fs.writeFileSync("state", JSON.stringify(state))
`, { mode: 0o755 })
  const result = spawnSync("bash", ["-c", script], { cwd, encoding: "utf8", timeout: 10000,
    env: { ...process.env, PATH: `${cwd}:${process.env.PATH}`, GITHUB_REPOSITORY: repository,
      PR_NUMBER: "1", GITHUB_RUN_ID: "2", EXPECTED_HEAD_SHA: head },
  })
  assert.equal(result.status, artifacts === null ? 1 : 0, result.stderr)
  return readFileSync(join(cwd, "edits"), "utf8")
}

test("a source review request permits publication; a current no-bottles PR needs no artifacts", t => {
  assert.equal(label(t, { labels: ["pr-pull", "CI-hold-published-head"] }), "--remove-label pr-pull\n--add-label pr-pull\n")
  assert.equal(label(t, { labels: ["CI-no-bottles"], artifacts: "" }), "--add-label pr-pull\n")
})

test("a green draft receives pr-pull so the sweep can publish once it is ready", t => {
  assert.equal(label(t, { labels: [], draft: true }), "--add-label pr-pull\n")
})

test("stale and newly held heads cannot request publication", t => {
  const stale = { sha: "b".repeat(40) }
  assert.equal(label(t, stale), "")
  for (const change of [stale, { labels: ["in progress"] }]) {
    assert.equal(label(t, { afterDownload: change }), "")
    assert.equal(label(t, { afterRemoval: change }), "--remove-label pr-pull\n")
  }
  assert.equal(label(t, { labels: [], failAdd: true }), "--add-label pr-pull\n")
})

test("an exhausted artifact listing fails the job rather than reporting an empty listing", t => {
  assert.equal(label(t, { artifacts: null }), "")
  assert.equal(label(t, { artifacts: "" }), "")
})
