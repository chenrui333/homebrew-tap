const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { chmodSync, copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")
const { ACTIVE_RUN_MS, recent, waitingMacosJobs } = require("./macos-demand")

const workflow = readFileSync(join(__dirname, "../workflows/autobump-formula.yml"), "utf8")
const shell = workflow.split("      - name: Bump formulae\n")[1].split("\n      - name: ")[0].split("        run: |\n")[1].replace(/^ {10}/gm, "")

// Runs the workflow's own shell. demand lists what each backlog reading returns, "" being a failed one;
// every formula in outdated opens a pull request.
function autobump(t, { formulae, outdated = formulae, demand, requested = "", runNumber = 0, openPrs = [], cooldowns = "",
  waiting = "", resume, failures = {}, orphan = "exit 1", changedHands = "" }) {
  const directory = mkdtempSync(join(tmpdir(), "autobump-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const file = name => join(directory, name)
  const lines = name => existsSync(file(name)) ? readFileSync(file(name), "utf8").trim().split("\n") : []
  const command = (name, body) => {
    writeFileSync(file(name), `#!/bin/bash\n${body}\n`)
    chmodSync(file(name), 0o755)
  }
  command("git", ":")
  command("autobump-publish.sh", `echo "$(basename "$2" .json)" >> "${file("prepared")}"; echo "https://github.com/$GITHUB_REPOSITORY/pull/1"`)
  command("autobump-orphaned-branch.sh", orphan)
  // Fails as often as failures lists a log for the formula.
  for (const [name, logs] of Object.entries(failures)) logs.forEach((log, index) => writeFileSync(file(`failure-${name}-${index}`), log))
  command("gh", `if [[ "$1 $2" == "pr list" ]]; then echo '${JSON.stringify(openPrs)}'; fi`)
  command("brew", `if [[ "$1" == "--repository" ]]; then echo "${directory}"; exit; fi
name="\${!#}"; name="\${name##*/}"
echo "$name" >> "${file("bumped")}"
for failure in "${directory}/failure-$name-"*; do
  if [[ -f "$failure" ]]; then cat "$failure"; mv "$failure" "${file("done")}"; exit 1; fi
done
[[ " ${outdated.join(" ")} " == *" $name "* ]] || exit 0
for argument in "$@"; do
  if [[ "$argument" == --write-pr-to=* ]]; then echo '{}' > "\${argument#*=}/$name.json"; exit; fi
done
exit 1`)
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
  writeFileSync(file("autobump-rejections.js"), `const [command, path, tap, ...rest] = process.argv.slice(2)
if (command === "list") process.stdout.write(${JSON.stringify(waiting)})
else require("node:fs").appendFileSync(${JSON.stringify(file("rejected"))}, rest.join("|") + "\\n")`)
  writeFileSync(file("autobump-source-guard.js"), changedHands === null ? "process.exit(1)"
    : `require("node:fs").writeFileSync(${JSON.stringify(file("guarded"))}, [process.env.GH_TOKEN, ...process.argv.slice(3)].join(" "))
process.stdout.write(${JSON.stringify(changedHands)})`)
  for (const helper of ["autobump-formula-failure.js", "autobump-pr-number.jq"]) {
    copyFileSync(join(__dirname, helper), file(helper))
  }
  if (resume) {
    mkdirSync(file("bump-rejections"))
    writeFileSync(file("bump-rejections/next-formula"), `${resume}\n`)
  }
  const result = spawnSync("/bin/bash", ["--noprofile", "--norc", "-e", "-c", shell], {
    encoding: "utf8",
    env: {
      PATH: `${directory}:${process.env.PATH}`, RUNNER_TEMP: directory, GITHUB_STEP_SUMMARY: file("summary"),
      GITHUB_REPOSITORY: "chenrui333/homebrew-tap", GITHUB_RUN_NUMBER: String(runNumber), GH_TOKEN: "bump-token",
      ACTIONS_TOKEN: "workflow-token", REQUESTED_FORMULAE: requested, INPUT_FORMULAE: requested || formulae.join(" "),
    },
  })
  assert.equal(result.status, changedHands === null ? 1 : 0, result.stderr + result.stdout)
  return { guarded: (lines("guarded")[0] ?? "").replace(directory, "TAP"), bumped: lines("bumped"), readings: lines("readings"), prepared: lines("prepared"), rejected: lines("rejected"),
    next: lines("bump-rejections/next-formula")[0],
    summary: lines("summary").join("\n"), output: result.stdout }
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

test("a backed-up queue still lets every run open three pull requests", t => {
  assert.deepEqual(autobump(t, { formulae: names(20), demand: [40, 40] }).bumped, names(3))
  assert.deepEqual(autobump(t, { formulae: names(20), demand: [6, 6] }).bumped, names(3))
})

test("up-to-date and already open formulae use neither the limit nor more API reads", t => {
  const openPrs = [{ number: 7, title: "f1 2.0", headRefName: "bump-f1-2.0" }]
  const { bumped, readings } = autobump(t, { formulae: names(30), outdated: ["f30"], openPrs, demand: [40] })
  assert.deepEqual(bumped, names(30).slice(1))
  assert.deepEqual(readings, ["workflow-token"])
})

test("an unreadable queue allows only the minimum instead of stopping or flooding", t => {
  const { bumped, output } = autobump(t, { formulae: names(20), demand: ["", ""] })
  assert.deepEqual(bumped, names(3))
  assert.match(output, /::warning::Could not read the macOS queue/)
})

test("formulae requested by hand are never deferred or reordered", t => {
  const { bumped, readings } = autobump(t, { requested: names(10).join(" "), formulae: names(10), demand: [], runNumber: 5 })
  assert.deepEqual(bumped, names(10))
  assert.deepEqual(readings, [])
})

test("a cooling formula is skipped without using the limit, and only that formula", t => {
  const { bumped, readings, summary, output } = autobump(t, { formulae: ["f1", "f10", "f2", "f3", "f4"], demand: [40], cooldowns: "f1\t7\n" })
  assert.deepEqual(bumped, ["f10", "f2", "f3"])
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

test("every new version goes through the checks before its pull request", t => {
  const { prepared, summary } = autobump(t, { formulae: ["f1", "f2"], outdated: ["f2"], demand: [0] })
  assert.deepEqual(prepared, ["f2"])
  assert.match(summary, /Bump commands completed: 2$/m)
})

test("a bump that needs a person is recorded with its reason, listed later and not tried again", t => {
  const reason = "caio needs maturin<2: maturin takes more than a resource, add it by hand"
  const failures = { f1: [`Python resources of f1 2.0 need a person: ${reason}\n`] }
  const { rejected, summary, output } = autobump(t, { formulae: ["f1"], outdated: [], failures, demand: [0] })
  assert.deepEqual(rejected, [`f1|python-resources|${reason}`])
  assert.ok(summary.includes(`- chenrui333/tap/f1: python-resources: ${reason}`), summary)
  assert.ok(output.includes(`failure (python-resources: ${reason})`), output)

  const waiting = "f1\tpython-resources since 2026-12-27, next try in 22h: x\n"
  const later = autobump(t, { formulae: ["f1", "f10"], waiting, demand: [0] })
  assert.deepEqual(later.bumped, ["f10"])
  assert.match(later.summary, /^- f1: python-resources since 2026-12-27, next try in 22h: x$/m)
  assert.deepEqual(autobump(t, { requested: "f1", formulae: ["f1"], waiting, demand: [] }).bumped, ["f1"])
})

test("a paused formula is left out of scheduled runs, named in every summary and bumped on request", t => {
  const waiting = "ktx\tcandidate-error since 2026-12-27, next try in 22h: x\n"
  const scheduled = autobump(t, { formulae: ["f1", "happy", "ktx", "ktx-tool"], waiting, demand: [0] })
  assert.deepEqual(scheduled.bumped, ["f1", "ktx-tool"])
  assert.match(scheduled.summary, /^- happy: paused: installs the proprietary Claude Code program$/m)
  assert.match(scheduled.summary, /^- ktx: paused: /m)
  assert.match(scheduled.summary, /^- Paused in scheduled runs [^\n]*: claude-agent-acp happy ktx /m)
  assert.deepEqual(autobump(t, { requested: "ktx", formulae: ["ktx"], demand: [] }).bumped, ["ktx"])
})

test("a formula whose repository changed hands is never bumped, also on request", t => {
  const changedHands = "f1\told/f1 moved to new/f1: check the new owner\n"
  const waiting = "f1\tpython-resources since 2026-12-27: x\n"
  const scheduled = autobump(t, { formulae: ["f1", "f10"], changedHands, waiting, demand: [0] })
  assert.deepEqual(scheduled.bumped, ["f10"])
  assert.equal(scheduled.guarded, "workflow-token TAP")
  assert.match(scheduled.summary, /^- f1: old\/f1 moved to new\/f1: check the new owner$/m)

  const requested = autobump(t, { requested: "f1 f2", formulae: ["f1", "f2"], changedHands, demand: [] })
  assert.deepEqual(requested.bumped, ["f2"])
  assert.equal(requested.guarded, "workflow-token TAP f1 f2")
  assert.match(requested.output, /::warning::Skipping f1: old\/f1 moved/)
})

test("nothing is bumped while the source repositories cannot be checked", t => {
  const { bumped, output } = autobump(t, { formulae: ["f1"], changedHands: null, demand: [0] })
  assert.deepEqual(bumped, [])
  assert.match(output, /::error::Could not check who holds/)
})

test("a bump blocked by an orphaned branch is retried once after its removal", t => {
  const conflict = " ! [rejected]        bump-f1-2.0 -> bump-f1-2.0 (non-fast-forward)\n"
  const removed = "Removing the orphaned branch bump-f1-2.0 at 0123."
  const orphan = `[[ "$2" == f1 ]] && grep -q bump-f1-2.0 "$3" && echo "${removed}"`
  const repaired = autobump(t, { formulae: ["f1"], failures: { f1: [conflict] }, orphan, demand: [0] })
  assert.deepEqual(repaired.bumped, ["f1", "f1"])
  assert.match(repaired.summary, /Bump commands completed: 1$/m)
  assert.ok(repaired.summary.includes(`- ${removed}`))

  const refused = autobump(t, { formulae: ["f1"], failures: { f1: [conflict] }, orphan: "echo 'somebody else worked on it'; exit 1", demand: [0] })
  assert.deepEqual(refused.bumped, ["f1"])
  assert.match(refused.summary, /^- chenrui333\/tap\/f1: orphaned-branch: somebody else worked on it$/m)
})

test("limited runs continue where the last one stopped and wrap around", t => {
  const formulae = names(8)
  const bumped = []
  let resume = "0 f1"
  for (let runNumber = 1; runNumber <= 3; runNumber += 1) {
    const run = autobump(t, { formulae, demand: [40, 40], runNumber, resume })
    bumped.push(...run.bumped)
    resume = run.next
  }
  assert.deepEqual(bumped, [...formulae, "f1"])
  assert.equal(resume, "3 f2")
})

test("a request by hand does not move the starting point, and an unknown one is ignored", t => {
  const { next } = autobump(t, { requested: "f2", formulae: ["f2"], demand: [], runNumber: 5, resume: "4 f7" })
  assert.equal(next, "5 f7")
  assert.equal(autobump(t, { formulae: names(8), demand: [40, 40], runNumber: 6, resume: next }).bumped[0], "f7")
  assert.deepEqual(autobump(t, { formulae: names(3), demand: [0], resume: "-1 removed" }).bumped, names(3))
})

test("a run that saved no position does not make the next one start at the same formula again", t => {
  const options = { formulae: names(8), demand: [40, 40], runNumber: 6 }
  assert.deepEqual(autobump(t, { ...options, resume: "4 f3" }).bumped, autobump(t, options).bumped)
  assert.notEqual(autobump(t, options).bumped[0], "f3")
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
