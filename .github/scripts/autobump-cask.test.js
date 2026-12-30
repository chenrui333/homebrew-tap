const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

const workflow = readFileSync(join(__dirname, "../workflows/autobump-cask.yml"), "utf8")
const shell = workflow.split("      - name: Bump casks\n")[1].split("        run: |\n")[1].replace(/^ {10}/gm, "")

const report = (latest, rest = "") => `==> chenrui333/tap/app\nCurrent cask version:     1.0\nLatest livecheck version: ${latest}\n${rest}`
const noPullRequests = "Duplicate pull requests:  none\nOpen bump pull requests:  none\n"
const macosCask = '  depends_on macos: :ventura\n'

// Runs the workflow's own shell for one cask. Returns the exit status, the output and brew's calls.
function autobump(t, cask, { output = "", pullRequestUrl = "", fails = "" } = {}) {
  const directory = mkdtempSync(join(tmpdir(), "autobump-cask-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const file = name => join(directory, name)
  const command = (name, body) => {
    writeFileSync(file(name), `#!/bin/bash\n${body}\n`)
    chmodSync(file(name), 0o755)
  }
  mkdirSync(file("Casks"))
  writeFileSync(file("Casks/app.rb"), cask)
  writeFileSync(file("report"), output)
  command("git", `[[ "$3 $4" == "ls-files :(glob)Casks/**/app.rb" ]] && echo Casks/app.rb; exit 0`)
  command("brew", `if [[ "$1" == "--repository" ]]; then echo "${directory}"; exit; fi
echo "$*" >> "${file("calls")}"
[[ "$1" == bump ]] && cat "${file("report")}"
[[ "$1" == bump-cask-pr || "$*" == *--open-pr* ]] && echo "${pullRequestUrl}"
[[ "$1" != "${fails}" ]]`)
  command("gh", `echo "gh $*" >> "${file("calls")}"; [[ "${fails}" != gh ]]`)
  const result = spawnSync("/bin/bash", ["--noprofile", "--norc", "-e", "-c", shell], {
    encoding: "utf8", env: { PATH: `${directory}:${process.env.PATH}`, GITHUB_REPOSITORY: "o/tap", INPUT_CASKS: "app" },
  })
  const calls = existsSync(file("calls")) ? readFileSync(file("calls"), "utf8").trim().split("\n") : []
  return { status: result.status, calls, output: result.stdout + result.stderr }
}

const check = "bump --full-name --cask chenrui333/tap/app"
const pullRequest = version => `bump-cask-pr --version=${version} --no-audit --no-browse --no-fork --message=Created by \`brew bump\` chenrui333/tap/app`

test("a cask that also supports Linux is bumped and audited by brew bump", t => {
  const cask = "  on_macos do\n    depends_on macos: :monterey\n  end\n"
  const { status, calls } = autobump(t, cask)
  assert.equal(status, 0)
  assert.deepEqual(calls, ["bump --full-name --no-fork --open-pr --cask chenrui333/tap/app"])
})

for (const [name, output, version] of [
  ["a new version", report("0.0.0-dev-610", noPullRequests), "0.0.0-dev-610"],
  ["a new version of a throttled cask", report("2.0,45 (throttled)", noPullRequests), "2.0,45"],
  ["an older version while the newest one cools down", report("3.0 (released less than 1 day ago)", `Bump-ready version:       2.0\n${noPullRequests}`), "2.0"],
]) {
  test(`${name} of a macOS cask gets a pull request without the audit`, t => {
    for (const cask of [macosCask, "  depends_on :macos\n"]) {
      const { status, calls } = autobump(t, cask, { output })
      assert.equal(status, 0)
      assert.deepEqual(calls, [check, pullRequest(version)])
    }
  })
}

for (const [name, output] of [
  ["is up to date", report("1.0")],
  ["is deprecated", report("skipped - deprecated")],
  ["has no version", "==> app\nCask uses `version :latest` so `brew bump` cannot check it.\n"],
  ["is disabled", "==> app\nCask is disabled so not accepting updates.\n"],
  ["already had a pull request for the version", report("2.0", "Duplicate pull requests:  app 2.0 (https://github.com/x/y/pull/1)\n")],
  ["has another open bump", report("2.0", "Duplicate pull requests:  none\nOpen bump pull requests:  app 1.9 (https://github.com/x/y/pull/1)\n")],
]) {
  test(`a macOS cask that ${name} is left alone`, t => {
    const { status, calls } = autobump(t, macosCask, { output })
    assert.equal(status, 0)
    assert.deepEqual(calls, [check])
  })
}

const pullRequestUrl = "https://github.com/o/tap/pull/7"
const label = "gh pr edit 7 --repo o/tap --add-label ci-skip-livecheck"
const throttled = (cask, setting = "days: 1") => `${cask}  livecheck do\n    url :url\n    throttle ${setting}\n  end\n`

test("only the pull request of a cask with a throttled livecheck skips the livecheck audit", t => {
  const output = report("2.0 (throttled)", noPullRequests)
  for (const cask of ["  depends_on :linux\n", macosCask]) {
    for (const setting of ["days: 1", "10"]) {
      const { status, calls } = autobump(t, throttled(cask, setting), { output, pullRequestUrl })
      assert.equal(status, 0)
      assert.equal(calls.at(-1), label)
    }
    // A comment is not a throttle.
    const { calls } = autobump(t, `  # throttle days: 1\n${cask}`, { output, pullRequestUrl })
    assert.ok(calls.every(call => !call.startsWith("gh")), calls.join("\n"))
  }
})

test("without a new pull request nothing is labeled, and a failed label fails the run", t => {
  const old = report("2.0 (throttled)", `Duplicate pull requests:  app 2.0 (${pullRequestUrl})\n`)
  assert.deepEqual(autobump(t, throttled(macosCask), { output: old }).calls, [check])
  const { status, output } = autobump(t, throttled(""), { pullRequestUrl, fails: "gh" })
  assert.equal(status, 1)
  assert.match(output, /Could not label the pull request for chenrui333\/tap\/app; add ci-skip-livecheck by hand/)
})

test("the run fails if a cask cannot be checked, understood or bumped", t => {
  const perArchitecture = report("arm:   2.0\n                          intel: 1.9", noPullRequests)
  for (const options of [
    { fails: "bump" }, { output: "app: 1.0 -> 2.0\n" }, { output: perArchitecture },
    { output: report("2.0", noPullRequests), fails: "bump-cask-pr" },
  ]) {
    const { status, output } = autobump(t, macosCask, options)
    assert.equal(status, 1, output)
    assert.match(output, /Failed cask bump attempts: chenrui333\/tap\/app/)
  }
})
