const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { chmodSync, copyFileSync, existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")
const { ACTIVE_RUN_MS, recent, waitingMacosJobs } = require("./macos-demand")

const workflow = readFileSync(join(__dirname, "../workflows/autobump-formula.yml"), "utf8")
const shell = workflow.split("      - name: Bump formulae\n")[1].split("        run: |\n")[1].replace(/^ {10}/gm, "")

// Runs the workflow's own shell. demand lists what each backlog reading returns, "" being a failed one;
// every formula in outdated opens a pull request.
function autobump(t, { formulae, outdated = formulae, demand, requested = "", runNumber = 0, openPrs = [], cooldowns = "" }) {
  const directory = mkdtempSync(join(tmpdir(), "autobump-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const file = name => join(directory, name)
  const lines = name => existsSync(file(name)) ? readFileSync(file(name), "utf8").trim().split("\n") : []
  const command = (name, body) => {
    writeFileSync(file(name), `#!/bin/bash\n${body}\n`)
    chmodSync(file(name), 0o755)
  }
  command("git", ":")
  command("gh", `if [[ "$1 $2" == "pr list" ]]; then echo '${JSON.stringify(openPrs)}'; fi`)
  command("brew", `if [[ "$1" == "--repository" ]]; then echo "${directory}"; exit; fi
name="\${!#}"; name="\${name##*/}"
echo "$name" >> "${file("bumped")}"
if [[ " ${outdated.join(" ")} " == *" $name "* ]]; then echo "https://github.com/$GITHUB_REPOSITORY/pull/1"; fi`)
  writeFileSync(file("demand"), JSON.stringify(demand))
  writeFileSync(file("macos-demand.js"), `const fs = require("node:fs")
fs.appendFileSync(${JSON.stringify(file("readings"))}, process.env.GH_TOKEN + "\\n")
const demand = JSON.parse(fs.readFileSync(${JSON.stringify(file("demand"))}, "utf8"))
const value = demand.shift()
fs.writeFileSync(${JSON.stringify(file("demand"))}, JSON.stringify(demand))
if (value === "" || value === undefined) process.exit(1)
console.log(value)`)
  writeFileSync(file("autobump-cooldown.js"), cooldowns === null ? "process.exit(1)"
    : `if (process.argv[2] !== ${JSON.stringify(directory)}) process.exit(1)\nprocess.stdout.write(${JSON.stringify(cooldowns)})`)
  for (const helper of ["autobump-formula-failure.js", "autobump-pr-number.jq"]) {
    copyFileSync(join(__dirname, helper), file(helper))
  }
  const result = spawnSync("/bin/bash", ["--noprofile", "--norc", "-e", "-c", shell], {
    encoding: "utf8",
    env: {
      PATH: `${directory}:${process.env.PATH}`, RUNNER_TEMP: directory, GITHUB_STEP_SUMMARY: file("summary"),
      GITHUB_REPOSITORY: "chenrui333/homebrew-tap", GITHUB_RUN_NUMBER: String(runNumber), GH_TOKEN: "bump-token",
      ACTIONS_TOKEN: "workflow-token", REQUESTED_FORMULAE: requested, INPUT_FORMULAE: requested || formulae.join(" "),
    },
  })
  assert.equal(result.status, 0, result.stderr + result.stdout)
  return { bumped: lines("bumped"), readings: lines("readings"), summary: lines("summary").join("\n"), output: result.stdout }
}

const names = count => Array.from({ length: count }, (_, index) => `f${index + 1}`)

test("an idle queue lets a run open pull requests until its own builds fill the queue", t => {
  const { bumped, readings, summary } = autobump(t, { formulae: names(20), demand: [0, 16] })
  assert.deepEqual(bumped, names(8))
  assert.equal(readings.length, 2)
  assert.match(summary, /deferred to a later run[^\n]*: 12$/m)
})

test("a run continues when the queue drained while it worked", t => {
  const { bumped } = autobump(t, { formulae: names(12), demand: [5, 5, 0] })
  assert.deepEqual(bumped, names(12))
})

test("a backed-up queue still lets every run open a pull request", t => {
  assert.deepEqual(autobump(t, { formulae: names(20), demand: [40, 40] }).bumped, names(1))
  assert.deepEqual(autobump(t, { formulae: names(20), demand: [6, 6] }).bumped, names(1))
})

test("up-to-date and already open formulae use neither the limit nor more API reads", t => {
  const openPrs = [{ number: 7, title: "f1 2.0", headRefName: "bump-f1-2.0" }]
  const { bumped, readings } = autobump(t, { formulae: names(30), outdated: ["f30"], openPrs, demand: [40] })
  assert.deepEqual(bumped, names(30).slice(1))
  assert.deepEqual(readings, ["workflow-token"])
})

test("an unreadable queue allows only the minimum instead of stopping or flooding", t => {
  const { bumped, output } = autobump(t, { formulae: names(20), demand: ["", ""] })
  assert.deepEqual(bumped, names(1))
  assert.match(output, /::warning::Could not read the macOS queue/)
})

test("formulae requested by hand are never deferred or reordered", t => {
  const { bumped, readings } = autobump(t, { requested: names(10).join(" "), formulae: names(10), demand: [], runNumber: 5 })
  assert.deepEqual(bumped, names(10))
  assert.deepEqual(readings, [])
})

test("a cooling formula is skipped without using the limit, and only that formula", t => {
  const { bumped, readings, summary, output } = autobump(t, { formulae: ["f1", "f10", "f2"], demand: [40], cooldowns: "f1\t7\n" })
  assert.deepEqual(bumped, ["f10"])
  assert.equal(readings.length, 2)
  assert.match(summary, /waiting out their cooldown: 1$/m)
  assert.match(summary, /^- f1: 7h left$/m)
  assert.match(output, /::notice::Skipping f1: .* waits 7h/)
})

test("a formula requested by hand ignores its cooldown", t => {
  assert.deepEqual(autobump(t, { requested: "f1", formulae: ["f1"], demand: [], cooldowns: "f1\t7\n" }).bumped, ["f1"])
})

test("an unreadable bump history cools nothing down", t => {
  const { bumped, output } = autobump(t, { formulae: names(3), demand: [0], cooldowns: null })
  assert.deepEqual(bumped, names(3))
  assert.match(output, /::warning::Could not read the bump history/)
})

test("every formula leads a run soon, so none is deferred forever", t => {
  const formulae = names(4)
  const first = new Set()
  for (let runNumber = 1900; runNumber < 1908; runNumber += 1) {
    const { bumped } = autobump(t, { formulae, outdated: [], demand: [0], runNumber })
    assert.deepEqual(bumped.toSorted(), formulae.toSorted())
    first.add(bumped[0])
  }
  assert.equal(first.size, formulae.length)
})

test("macOS demand counts waiting jobs and those a run has yet to request", () => {
  const job = (status, label) => ({ status, labels: [label] })
  assert.equal(waitingMacosJobs([job("queued", "macos-26"), job("in_progress", "macos-15"), job("queued", "ubuntu-latest")]), 1)
  assert.equal(waitingMacosJobs([job("completed", "macos-latest"), job("queued", "xcode-27"), job("queued", "xcode-27")]), 2)
  assert.equal(waitingMacosJobs([job("completed", "macos-26"), job("in_progress", "ubuntu-latest")]), 0)
  assert.equal(waitingMacosJobs([job("completed", "ubuntu-24.04"), job("in_progress", "ubuntu-24.04-arm")]), 2)
  assert.equal(waitingMacosJobs([job("completed", "ubuntu-24.04")]), 0)
})

test("runs stuck as active for days are not demand", () => {
  const now = Date.parse("2026-12-25T00:00:00Z")
  assert.equal(recent({ run_started_at: "2026-07-13T02:38:25Z" }, now), false)
  assert.equal(recent({ run_started_at: new Date(now - ACTIVE_RUN_MS + 1).toISOString() }, now), true)
})
