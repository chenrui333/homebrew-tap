const assert = require("node:assert/strict")
const { execFileSync, spawnSync } = require("node:child_process")
const { chmodSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")
const { check, lookUp, sources } = require("./autobump-source-guard")

const repository = (databaseId, nameWithOwner, createdAt = "2026-01-01T00:00:00Z") => ({ databaseId, nameWithOwner, createdAt })
const formulae = { alpha: ["Old/alpha"] }

test("only the addresses that decide the next version count", () => {
  assert.deepEqual(sources(`class Alpha < Formula
  homepage "https://github.com/page/alpha"
  url "https://github.com/one/alpha.js/archive/refs/tags/v1.0.tar.gz"
  # url "https://github.com/comment/alpha"
  head "https://github.com/two/alpha.git", branch: "main"

  livecheck do
    url "https://api.github.com/repos/three/alpha/releases"
  end

  resource "extra" do
    url "https://github.com/resource/extra/archive/v1.tar.gz"
  end

  def install
    url "https://github.com/install/alpha"
  end

  test do
    url "https://github.com/test/alpha"
  end
end
`), ["one/alpha.js", "two/alpha", "three/alpha"])
  assert.deepEqual(sources(`  def tool = bin/"alpha"

  livecheck do
    url "https://github.com/one/alpha"
  end
`), ["one/alpha"])
  assert.deepEqual(sources('  url "https://proxy.golang.org/github.com/!one!two/alpha/@v/v1.0.zip"\n'), ["onetwo/alpha"])
  assert.deepEqual(sources('  url "https://files.pythonhosted.org/packages/alpha-1.0.tar.gz"\n'), [])
})

test("a repository of another owner is blocked, a new name with the same owner is not", () => {
  const moved = check(formulae, { "Old/alpha": repository(1, "New/alpha") }, { "old/alpha": 1 })
  assert.deepEqual(moved.blocked, [["alpha", "Old/alpha moved to New/alpha: check the new owner, then update the address"]])
  assert.deepEqual(moved.recorded, { "old/alpha": 1 })
  assert.equal(check(formulae, { "Old/alpha": repository(1, "New/alpha") }, {}, { accept: true }).blocked.length, 1)
  assert.deepEqual(check(formulae, { "Old/alpha": repository(1, "old/beta") }, {}), { blocked: [], recorded: { "old/alpha": 1 } })
})

test("another repository under a known name stays blocked until somebody accepts it", () => {
  const found = { "Old/alpha": repository(2, "Old/alpha") }
  const first = check(formulae, found, { "old/alpha": 1 })
  assert.match(first.blocked[0][1], /^Old\/alpha is another repository than before \(id 1, now 2 /)
  assert.equal(check(formulae, found, first.recorded).blocked.length, 1)
  assert.deepEqual(check(formulae, found, first.recorded, { accept: true }), { blocked: [], recorded: { "old/alpha": 2 } })
})

test("whoever takes a name that was free or redirected at the first look is blocked", () => {
  for (const before of [null, repository(1, "New/alpha")]) {
    const { recorded } = check(formulae, { "Old/alpha": before }, {})
    const later = check(formulae, { "Old/alpha": repository(2, "Old/alpha") }, recorded)
    assert.match(later.blocked[0][1], /another repository than before/)
    assert.deepEqual(later.recorded, recorded)
  }
})

test("without a recorded id, a repository younger than its address in the tap stays blocked", () => {
  const found = { "Old/alpha": repository(2, "Old/alpha", "2026-06-02T00:00:00Z") }
  const addedAt = () => Date.parse("2026-06-01T00:00:00Z")
  const first = check(formulae, found, {}, { addedAt })
  assert.match(first.blocked[0][1], /id unknown, now 2 from 2026-06-02/)
  assert.equal(check(formulae, found, first.recorded, { addedAt }).blocked.length, 1)
  assert.deepEqual(check(formulae, found, first.recorded, { accept: true }), { blocked: [], recorded: { "old/alpha": 2 } })
  assert.deepEqual(check(formulae, found, {}, { addedAt: () => Date.parse("2026-06-03T00:00:00Z") }).blocked, [])
})

test("a name that was free for a while keeps its id, and an address without an answer is blocked", () => {
  const gone = check(formulae, { "Old/alpha": null }, { "old/alpha": 1 })
  assert.deepEqual(gone, { blocked: [], recorded: { "old/alpha": 1 } })
  assert.match(check(formulae, {}, { "old/alpha": 1 }).blocked[0][1], /^GitHub did not say who holds Old\/alpha/)
})

test("repositories are read in batches, and only NOT_FOUND means that one is gone", () => {
  const addresses = Array.from({ length: 101 }, (_, index) => `owner/r${index}`)
  let queries = 0
  const found = lookUp(addresses, query => {
    queries += 1
    const data = Object.fromEntries([...query.matchAll(/(r\d+): repository\(owner: "owner", name: "(r\d+)"\)/g)]
      .map(([, alias, name]) => [alias, ["r0", "r1"].includes(name) ? null : repository(1, `owner/${name}`)]))
    return { data, errors: queries === 1 ? [{ type: "NOT_FOUND", path: ["r0"] }, { type: "FORBIDDEN", path: ["r1"] }] : undefined }
  })
  assert.equal(queries, 2)
  assert.equal(found["owner/r0"], null)
  assert.equal("owner/r1" in found, false)
  assert.equal(found["owner/r100"].nameWithOwner, "owner/r100")
})

test("the command records ids, checks only requested formulae and needs a name to accept a new repository", t => {
  const directory = mkdtempSync(join(tmpdir(), "source-guard-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const ids = join(directory, "ids.json")
  mkdirSync(join(directory, "Formula/a"), { recursive: true })
  for (const name of ["alpha", "beta"]) {
    writeFileSync(join(directory, `Formula/a/${name}.rb`), `  url "https://github.com/old/${name}/archive/v1.tar.gz"\n`)
  }
  const git = (date, ...args) => execFileSync("git", ["-C", directory, "-c", "user.name=a", "-c", "user.email=a@b", ...args],
    { env: { ...process.env, GIT_AUTHOR_DATE: date, GIT_COMMITTER_DATE: date } })
  git("", "init", "--quiet")
  git("", "add", "Formula")
  git("2026-03-01T00:00:00Z", "commit", "--quiet", "-m", "alpha 1.0 (new formula)")
  // gh fails when a repository is missing, but prints the others.
  writeFileSync(join(directory, "gh"), `#!/bin/bash
[[ "$*" == *'"beta"'* ]] && beta=', "r1": null' errors=', "errors": [{"type": "NOT_FOUND", "path": ["r1"]}]'
echo '{"data": {"r0": {"databaseId": '"$ID"', "nameWithOwner": "old/alpha", "createdAt": "'"$CREATED"'"}'"$beta}$errors}"
[[ -z "$beta" ]]
`)
  chmodSync(join(directory, "gh"), 0o755)
  const run = (id, names = [], accept = "", created = "2026-02-01T00:00:00Z") => {
    const result = spawnSync(process.execPath, [join(__dirname, "autobump-source-guard.js"), ids, directory, ...names],
      { encoding: "utf8", env: { PATH: `${directory}:${process.env.PATH}`, ID: String(id), CREATED: created, ACCEPT_NEW_SOURCE: accept } })
    assert.equal(result.status, 0, result.stderr)
    return [result.stdout, JSON.parse(readFileSync(ids, "utf8"))["old/alpha"]]
  }
  assert.deepEqual(run(1), ["", 1])
  assert.match(run(2, [], "true")[0], /^alpha\told\/alpha is another repository/)
  assert.match(run(2, ["chenrui333/tap/alpha"])[0], /^alpha\t/)
  assert.deepEqual(run(2, ["alpha"], "true"), ["", 2])
  assert.match(run(2, ["omega"])[0], /^omega\tno formula file has this name/)

  // After a lost cache, the history tells when the tap started to use the address.
  rmSync(ids)
  assert.match(run(3, ["alpha"], "", "2026-04-01T00:00:00Z")[0], /^alpha\t.*id unknown, now 3/)
  writeFileSync(join(directory, "Formula/a/alpha.rb"), '  url "https://github.com/Old/alpha/archive/v2.tar.gz"\n')
  git("2026-05-01T00:00:00Z", "commit", "--quiet", "-am", "alpha 2.0")
  rmSync(ids)
  assert.match(run(3, ["alpha"], "", "2026-04-01T00:00:00Z")[0], /^alpha\t/)
  writeFileSync(join(directory, "Formula/a/alpha.rb"), '  url "https://github.com/old/beta/archive/v2.tar.gz"\n')
  git("2026-05-02T00:00:00Z", "commit", "--quiet", "-am", "alpha: new address")
  rmSync(ids)
  assert.equal(run(3, ["alpha"], "", "2026-04-01T00:00:00Z")[0].includes("another repository"), false)
})
