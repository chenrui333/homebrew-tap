const assert = require("node:assert/strict")
const { execFileSync, spawnSync } = require("node:child_process")
const { chmodSync, copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")
const { classifyBumpFailure, failureReason } = require("./autobump-formula-failure")
const { RETRY_HOURS, reject, waiting } = require("./autobump-rejections")

const bot = ["BrewTestBot", "1589480+BrewTestBot@users.noreply.github.com"]
const file = "Formula/e/example.rb"

// A tap clone with a remote, a stand-in for python-resources.py, and a gh that records its calls.
function setup(t, { tool = "echo repaired >> \"$2\"; echo 'added calver 1.0'", guard = "", python = true, openPrs = 0, createFails = false, found = "" } = {}) {
  const root = mkdtempSync(join(tmpdir(), "autobump-publish-"))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  const path = name => join(root, name)
  const tap = path("tap")
  const git = (...args) => execFileSync("git", ["-C", tap, ...args], { encoding: "utf8" }).trim()
  const executable = (name, body) => {
    writeFileSync(path(name), body)
    chmodSync(path(name), 0o755)
  }
  execFileSync("git", ["init", "--quiet", "--bare", "--initial-branch=main", path("remote.git")])
  execFileSync("git", ["clone", "--quiet", path("remote.git"), tap], { stdio: "ignore" })
  git("config", "user.name", bot[0])
  git("config", "user.email", bot[1])
  mkdirSync(join(tap, "Formula/e"), { recursive: true })
  writeFileSync(join(tap, file), python ? "include Language::Python::Virtualenv\nversion 1\n" : "version 1\n")
  git("add", ".")
  git("commit", "--quiet", "-m", "base")
  git("push", "--quiet", "origin", "HEAD:refs/heads/main")
  git("fetch", "--quiet", "origin")
  git("switch", "--quiet", "--detach", "origin/main")

  mkdirSync(path("bin"))
  for (const name of ["autobump-publish.sh", "autobump-orphaned-branch.sh"]) copyFileSync(join(__dirname, name), path(name))
  writeFileSync(path("tool.sh"), `env > "${path("tool-env")}"\n${tool}\n`)
  writeFileSync(path("autobump-release-guard.js"), `const fs = require("node:fs"), { GH_TOKEN, HOMEBREW_GITHUB_API_TOKEN } = process.env
const [oldFile, newFile, version] = process.argv.slice(2)
fs.writeFileSync(${JSON.stringify(path("guarded"))}, JSON.stringify([fs.readFileSync(oldFile, "utf8"), fs.readFileSync(newFile, "utf8"), version, GH_TOKEN, HOMEBREW_GITHUB_API_TOKEN ?? null]))
${guard}`)
  executable("bin/python3", `#!/bin/bash\nshift\nexec bash "${path("tool.sh")}" "$@"\n`)
  executable("bin/brew", `#!/bin/bash\necho "brew $*" >> "${path("calls")}"\n`)
  executable("bin/gh", `#!/bin/bash
echo "gh $*" >> "${path("calls")}"
if [[ "$2" == list && "$*" == *".[].url"* ]]; then ${found === null ? "exit 1" : `printf '%s' '${found}'; exit`}; fi
if [[ "$2" == list ]]; then echo ${openPrs}; exit; fi
while (($#)); do if [[ "$1" == --body-file ]]; then cat "$2" > "${path("body")}"; fi; shift; done
${createFails ? "exit 1" : "echo https://github.com/chenrui333/homebrew-tap/pull/7"}
`)
  writeFileSync(path("proposal.json"), JSON.stringify({
    base: git("rev-parse", "HEAD"), version: "2.0", title: "example 2.0", body: "Created by `brew bump`\n",
    formulae: { example: "version 2\n" },
  }))
  const script = (name, ...args) => {
    const result = spawnSync("bash", [path(name), tap, ...args], {
      encoding: "utf8",
      env: { ...process.env, PATH: `${path("bin")}:${process.env.PATH}`, GITHUB_REPOSITORY: "chenrui333/homebrew-tap",
        GH_TOKEN: "maintainer-token", HOMEBREW_GITHUB_API_TOKEN: "maintainer-token", ACTIONS_TOKEN: "workflow-token" },
    })
    return { status: result.status, output: result.stdout + result.stderr }
  }
  return {
    path, git, script,
    bump: () => script("autobump-publish.sh", path("proposal.json")),
    calls: () => existsSync(path("calls")) ? readFileSync(path("calls"), "utf8") : "",
    remote: branch => git("ls-remote", "origin", `refs/heads/${branch}`).split("\t")[0],
    // Leaves a pushed bump branch behind, with one commit per author.
    leaveBranch: (...authors) => {
      for (const [name, email] of authors) {
        writeFileSync(join(tap, file), `by ${name}\n`)
        git("-c", `user.name=${name}`, "-c", `user.email=${email}`, "commit", "--quiet", "-am", "example 2.0")
      }
      git("push", "--quiet", "origin", "HEAD:refs/heads/bump-example-2.0")
      git("switch", "--quiet", "--detach", "origin/main")
      return git("ls-remote", "origin", "refs/heads/bump-example-2.0").split("\t")[0]
    },
  }
}

test("a repaired bump is one commit under brew's branch, title, body and author", t => {
  const tap = setup(t)
  const { status, output } = tap.bump()
  assert.equal(status, 0, output)
  // The workflow finds the pull request by a line that holds only its URL.
  assert.match(output, /^https:\/\/github\.com\/chenrui333\/homebrew-tap\/pull\/7$/m)
  assert.match(output, /^Python resources: added calver 1\.0$/m)
  tap.git("fetch", "--quiet", "origin", "bump-example-2.0")
  assert.equal(tap.git("log", "--format=%an <%ae> %s", "origin/main..FETCH_HEAD"), `${bot[0]} <${bot[1]}> example 2.0`)
  assert.equal(tap.git("show", `FETCH_HEAD:${file}`), "version 2\nrepaired")
  assert.equal(readFileSync(tap.path("body"), "utf8"), "Created by `brew bump`\n")
  assert.match(tap.calls(), /^brew audit --formula chenrui333\/tap\/example\ngh pr create .*--base main --head bump-example-2\.0 --title example 2\.0 /)
})

test("a formula without Python resources is published as brew wrote it, after the check of its release", t => {
  const tap = setup(t, { python: false })
  const { status, output } = tap.bump()
  assert.equal(status, 0, output)
  tap.git("fetch", "--quiet", "origin", "bump-example-2.0")
  assert.equal(tap.git("show", `FETCH_HEAD:${file}`), "version 2")
  assert.doesNotMatch(tap.calls(), /^brew/m)
  assert.equal(existsSync(tap.path("tool-env")), false)
  assert.deepEqual(JSON.parse(readFileSync(tap.path("guarded"), "utf8")), ["version 1\n", "version 2\n", "2.0", "workflow-token", null])
})

test("an implausible release opens nothing, and one that cannot be checked is an infrastructure failure", t => {
  const refused = setup(t, { guard: `console.log("2.0 is from 2026-06-17, older than our 1.0 from 2026-10-28"); process.exit(1)` })
  const { status, output } = refused.bump()
  assert.equal(status, 1)
  assert.equal(refused.remote("bump-example-2.0"), "")
  assert.equal(refused.calls(), "")
  assert.equal(classifyBumpFailure(output), "implausible-release")
  assert.equal(failureReason(output), "2.0 is from 2026-06-17, older than our 1.0 from 2026-10-28")

  const unknown = setup(t, { guard: `console.log("could not read package metadata: x"); process.exit(75)` }).bump()
  assert.equal(unknown.status, 1)
  assert.equal(classifyBumpFailure(unknown.output), "infrastructure")
})

test("a bump that needs no repair is not audited twice", t => {
  const tap = setup(t, { tool: ":" })
  assert.equal(tap.bump().status, 0)
  assert.doesNotMatch(tap.calls(), /^brew/m)
})

test("no token reaches the step that reads package files", t => {
  const tap = setup(t)
  tap.bump()
  assert.doesNotMatch(readFileSync(tap.path("tool-env"), "utf8"), /maintainer-token|workflow-token/)
})

test("a bump that cannot be repaired opens nothing and names the reason", t => {
  const tap = setup(t, { tool: "echo 'caio needs maturin<2: maturin takes more than a resource, add it by hand'; exit 1" })
  const { status, output } = tap.bump()
  assert.equal(status, 1)
  assert.equal(tap.remote("bump-example-2.0"), "")
  assert.equal(tap.calls(), "")
  assert.equal(classifyBumpFailure(output), "python-resources")
  assert.equal(failureReason(output), "caio needs maturin<2: maturin takes more than a resource, add it by hand")
})

test("an unreachable package index is an infrastructure failure, not a verdict", t => {
  const { status, output } = setup(t, { tool: "echo 'could not read package metadata: https://pypi.org/x: gone'; exit 75" }).bump()
  assert.equal(status, 1)
  assert.equal(classifyBumpFailure(output), "infrastructure")
})

test("a pull request that cannot be created leaves no branch behind", t => {
  const tap = setup(t, { createFails: true })
  assert.equal(tap.bump().status, 1)
  assert.equal(tap.remote("bump-example-2.0"), "")
})

test("a pull request whose creation only seemed to fail keeps its branch and counts as opened", t => {
  const url = "https://github.com/chenrui333/homebrew-tap/pull/8"
  const tap = setup(t, { createFails: true, found: url })
  const { status, output } = tap.bump()
  assert.equal(status, 0, output)
  assert.ok(output.split("\n").includes(url))
  assert.notEqual(tap.remote("bump-example-2.0"), "")
})

test("the branch stays when nobody can tell whether it has a pull request", t => {
  const tap = setup(t, { createFails: true, found: null })
  assert.equal(tap.bump().status, 1)
  assert.notEqual(tap.remote("bump-example-2.0"), "")
})

test("an existing branch is never overwritten, and the conflict is recognized", t => {
  const tap = setup(t)
  const sha = tap.leaveBranch(["Rui Chen", "rui@chenrui.dev"])
  const { status, output } = tap.bump()
  assert.equal(status, 1)
  assert.equal(tap.remote("bump-example-2.0"), sha)
  assert.equal(classifyBumpFailure(output), "branch-conflict")
})

test("a branch that only the bot worked on and no open pull request uses is removed, then the bump works", t => {
  const tap = setup(t)
  const sha = tap.leaveBranch(bot)
  writeFileSync(tap.path("log"), tap.bump().output)
  const { status, output } = tap.script("autobump-orphaned-branch.sh", "example", tap.path("log"))
  assert.equal(status, 0, output)
  assert.match(output, new RegExp(`^Removing the orphaned branch bump-example-2\\.0 at ${sha}\\.$`, "m"))
  assert.equal(tap.remote("bump-example-2.0"), "")
  assert.equal(tap.bump().status, 0)
})

const kept = [
  ["a person added a commit", [bot, ["Rui Chen", "rui@chenrui.dev"]], {}, "example", /has commits by somebody else/],
  ["an open pull request uses it", [bot], { openPrs: 1 }, "example", /an open pull request uses/],
  ["it belongs to another formula", [bot], {}, "exam", /names no rejected branch of exam\./],
]
for (const [name, authors, options, formula, reason] of kept) {
  test(`a conflicting branch stays when ${name}`, t => {
    const tap = setup(t, options)
    const sha = tap.leaveBranch(...authors)
    writeFileSync(tap.path("log"), " ! [rejected]        bump-example-2.0 -> bump-example-2.0 (fetch first)\n")
    const { status, output } = tap.script("autobump-orphaned-branch.sh", formula, tap.path("log"))
    assert.equal(status, 1)
    assert.match(output, reason)
    assert.equal(tap.remote("bump-example-2.0"), sha)
  })
}

test("a bump that needs a person waits a day, keeps its first date, and is tried again after a change", () => {
  const hour = 60 * 60 * 1000
  const start = Date.parse("2026-12-27T00:15:00Z")
  const blobs = { example: "a", other: "b" }
  let records = reject({}, blobs, start, "example", "python-resources", "caio needs maturin")
  assert.deepEqual(waiting(records, blobs, start + 2 * hour),
    [["example", "python-resources since 2026-12-27, next try in 22h: caio needs maturin"]])
  assert.deepEqual(waiting(records, { ...blobs, example: "changed" }, start + 2 * hour), [])
  assert.deepEqual(waiting(records, blobs, start + RETRY_HOURS * hour), [])
  records = reject(records, blobs, start + 25 * hour, "example", "python-resources", "caio needs\nmaturin")
  assert.match(waiting(records, blobs, start + 26 * hour)[0][1], /since 2026-12-27, next try in 23h: caio needs maturin$/)
})

test("failures that can pass without a change are not held back", () => {
  for (const kind of ["branch-conflict", "orphaned-branch", "upstream-404"]) {
    assert.deepEqual(reject({}, { example: "a" }, 0, "example", kind, ""), {})
  }
})
