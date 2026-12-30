const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { chmodSync, mkdtempSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")
const { check, source } = require("./autobump-release-guard")

const github = tag => `  url "https://github.com/o/r/archive/refs/tags/${tag}.tar.gz"\n  sha256 "1"\n`
// Bumps from one tag to another; dates holds [release, commit] for the old and the new one.
const bump = (from, to, version, dates, latest = to) =>
  check(github(from), github(to), version, { github: async () => ({ latest, dates }) })

test("a stray older tag with a higher number is refused", async () => {
  // eca on 2026-10-31
  const dates = [["2026-10-28T15:50:26Z", "2026-10-28T15:33:45Z"], ["2026-06-17T13:52:33Z", "2026-06-17T13:36:32Z"]]
  assert.equal(await bump("0.169.0", "141.0", "141.0", dates, "0.169.0"), "141.0 is from 2026-06-17, older than our 0.169.0 from 2026-10-28")
  assert.match(await bump("0.169.0", "141.0", "141.0", [[, dates[0][1]], [, dates[1][1]]]), /older than our 0\.169\.0/)
})

test("a newer date of either kind, a small difference or a missing date is enough to pass", async () => {
  const old = "2026-10-01T00:00:00Z", recent = "2026-10-28T00:00:00Z"
  assert.equal(await bump("v1.0", "v1.1", "1.1", [[old, recent], [recent, old]]), null) // tagged on an older branch
  assert.equal(await bump("v1.0", "v1.1", "1.1", [[recent, old], [old, recent]]), null) // releases published again
  assert.equal(await bump("v1.0", "v1.1", "1.1", [["2026-10-28T00:30:00Z"], [recent]]), null)
  assert.equal(await bump("v1.0", "v1.1", "1.1", [[recent, undefined], [undefined, old]]), null)
})

test("an absurd jump needs support from upstream's latest release", async () => {
  const dates = [["2026-10-01T00:00:00Z"], ["2026-10-28T00:00:00Z"]]
  assert.equal(await bump("v0.169.0", "v141.0", "141.0", dates, "v0.170.0"), "141.0 is far from our 0.x, and upstream's latest release is v0.170.0")
  assert.equal(await bump("v3.2.0", "v2026.1.0", "2026.1.0", dates), null)
  assert.equal(await bump("v3.2.0", "v2026.1.0", "2026.1.0", dates, "v2026.2.0"), null)
  assert.equal(await bump("v1.9.0", "v12.0.0", "12.0.0", dates, "v1.9.0"), null)
  // Hosts that are not asked: only the number counts.
  const other = version => `  url "https://example.org/download/tool-${version}.tar.gz"\n`
  assert.match(await check(other("0.9"), other("141.0"), "141.0"), /upstream's latest release is unknown/)
  assert.equal(await check(other("20261101.2"), other("20261230.1"), "20261230.1"), null)
})

test("a moved source is not compared, and an unreadable one passes", async () => {
  const fail = () => assert.fail("asked upstream")
  assert.equal(await check(github("v1.0"), github("v2.0").replace("o/r", "o/new"), "2.0", { github: fail }), null)
  assert.equal(await check("  head \"x\"\n", github("v2.0"), "2.0", { github: fail }), null)
})

for (const [url, expected] of [
  ['"https://github.com/o/r/archive/refs/tags/cli%2Fv1.2.tar.gz"', ["github", "o/r", "cli/v1.2"]],
  ['"https://github.com/o/r.js/releases/download/v1.2/r-1.2.tar.gz"', ["github", "o/r.js", "v1.2"]],
  [`"https://github.com/o/r/archive/${"a".repeat(40)}.tar.gz"`, ["github", "o/r", "a".repeat(40)]],
  ['"https://github.com/o/r.git",\n      tag:      "v1.2",\n      revision: "abc"', ["github", "o/r", "v1.2"]],
  ['"https://registry.npmjs.org/@s/some-tool/-/some-tool-1.2.0-beta.1.tgz"', ["npm", "@s/some-tool", "1.2.0-beta.1"]],
  ['"https://files.pythonhosted.org/packages/ab/cd/ef/some_tool-1.2.tar.gz"', ["pypi", "some_tool", "1.2"]],
  ['"https://static.crates.io/crates/some-tool/some-tool-1.2.0.crate"', ["crates", "some-tool", "1.2.0"]],
]) {
  test(`the source ${url} is recognized`, () => {
    const formula = `class A < Formula\n  url ${url}\n\n  resource "b" do\n    url "https://github.com/x/y/archive/v9.tar.gz"\n  end\nend\n`
    const [registry, name, release] = expected
    assert.deepEqual(source(formula), { registry, name, release })
  })
}

test("the command asks GitHub, prints the reason and fails", t => {
  const directory = mkdtempSync(join(tmpdir(), "release-guard-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const file = name => join(directory, name)
  writeFileSync(file("old.rb"), github("0.169.0"))
  writeFileSync(file("new.rb"), github("141.0"))
  // gh fails when a release is missing, but prints the others.
  writeFileSync(file("gh"), `#!/bin/bash
[[ "$*" == *'release(tagName: "141.0")'*'"refs/tags/141.0^{commit}"'* ]] || exit 1
echo '{"data": {"repository": {"latestRelease": null, "r0": null, "r1": null,
  "c0": {"committedDate": "2026-10-28T15:33:45Z"}, "c1": {"committedDate": "2026-06-17T13:36:32Z"}}}}'
exit 1
`)
  chmodSync(file("gh"), 0o755)
  const result = spawnSync(process.execPath, [join(__dirname, "autobump-release-guard.js"), file("old.rb"), file("new.rb"), "141.0"],
    { encoding: "utf8", env: { PATH: `${directory}:${process.env.PATH}` } })
  assert.equal(result.stdout, "141.0 is from 2026-06-17, older than our 0.169.0 from 2026-10-28\n")
  assert.equal(result.status, 1)
})
