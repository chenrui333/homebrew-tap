const assert = require("node:assert/strict")
const { execFileSync, spawnSync } = require("node:child_process")
const { mkdtempSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

const script = join(__dirname, "report-broken-links.js")
const dead = (url, overrides = {}) => ({
  url, status: { text: "Rejected status code: 404 Not Found", code: 404 }, span: { line: 9, column: 3 }, ...overrides,
})

// Runs the real script in a repository whose HEAD stands for the pull request's base.
function verdict(t, links, { base = "HEAD", exitCode = "2", report } = {}) {
  const directory = mkdtempSync(join(tmpdir(), "broken-links-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  // A personal git configuration can start background processes that race the cleanup.
  const { GITHUB_STEP_SUMMARY, ...inherited } = process.env
  const env = { ...inherited, GIT_CONFIG_GLOBAL: "/dev/null", GIT_CONFIG_NOSYSTEM: "1" }
  const git = (...args) => execFileSync("git", ["-c", "user.name=t", "-c", "user.email=t@example.com",
    "-c", "maintenance.auto=false", ...args], { cwd: directory, env })
  git("init", "--quiet")
  writeFileSync(join(directory, "demo.rb"), 'homepage "https://dead.example/"\n')
  writeFileSync(join(directory, "report.md"),
    "[demo](https://github.com/gone/tool-extra) [npm](https://www.npmjs.com/package/gone). See https://plain.example/a.\n" +
    "error: https://web.archive.org/web/2020/https://archived.example/page https://plain.example/dir/\n")
  git("add", ".")
  git("commit", "--quiet", "-m", "base")
  // Only in the pull request: the base commit does not have it.
  writeFileSync(join(directory, "report.md"), "https://new.example/\n")
  writeFileSync(join(directory, "out.json"), JSON.stringify(report ?? { total: 20, error_map: { "report.md": links }, timeout_map: {} }))
  return spawnSync(process.execPath, [script, "out.json"], {
    cwd: directory, encoding: "utf8", env: { ...env, LYCHEE_EXIT_CODE: exitCode, BASE_REF: base },
  })
}

test("a pull request passes, with a warning, when its dead links are already in the base tree", t => {
  const result = verdict(t, [
    dead("https://dead.example/"), dead("https://plain.example/a"),
    dead("https://registry.npmjs.org/gone", { remap: { original: { url: "https://www.npmjs.com/package/gone" } } }),
  ])
  assert.equal(result.status, 0, result.stderr)
  assert.match(result.stdout, /^::warning file=report\.md,line=9::https:\/\/dead\.example\/: Rejected status code: 404/m)
  assert.doesNotMatch(result.stdout, /^::error/m)
})

test("a broken link the pull request introduces fails next to an existing one", t => {
  const result = verdict(t, [dead("https://dead.example/"), dead("https://new.example/")])
  assert.equal(result.status, 1, result.stderr)
  assert.match(result.stdout, /^::error file=report\.md,line=9::https:\/\/new\.example\//m)
  assert.match(result.stdout, /^::warning .*dead\.example/m)
})

test("a base link counts only as the whole link, in the same case", t => {
  for (const url of [
    "https://github.com/gone/tool", "https://github.com/gone", "https://plain.example/dir",
    "https://archived.example/page", "https://plain.example/A",
  ]) {
    assert.equal(verdict(t, [dead(url)]).status, 1, url)
  }
  assert.equal(verdict(t, [dead("https://plain.example/dir/")]).status, 0)
})

test("a missing local file or an unparsable link fails even when the base contains its text", t => {
  // lychee reports links such as [guide](/docs/missing.md) and [x](https://) with the URL "error:".
  for (const url of ["error:", "file:///work/docs/missing.md"]) {
    const result = verdict(t, [dead("https://dead.example/"), dead(url)])
    assert.equal(result.status, 1, url)
    assert.ok(result.stdout.includes(`::error file=report.md,line=9::${url}: `), result.stdout)
  }
})

test("a report that counts more broken links than it lists fails", t => {
  const report = counts => ({ total: 20, error_map: { "report.md": [dead("https://dead.example/")] }, timeout_map: {}, ...counts })
  assert.equal(verdict(t, [], { report: report({ errors: 1, timeouts: 0 }) }).status, 0)
  for (const counts of [{ errors: 2, timeouts: 0 }, { errors: 1, timeouts: 1 }]) {
    const result = verdict(t, [], { report: report(counts) })
    assert.notEqual(result.status, 0)
    assert.match(result.stderr, /counted 2 broken links but listed 1/)
  }
})

test("a new link that times out fails", t => {
  const report = { total: 20, error_map: {}, timeout_map: { "report.md": [dead("https://new.example/")] } }
  assert.equal(verdict(t, [], { report }).status, 1)
})

test("without a base every dead link fails", t => {
  const result = verdict(t, [dead("https://dead.example/")], { base: "" })
  assert.equal(result.status, 1, result.stderr)
  assert.match(result.stdout, /^::error .*dead\.example/m)
})

test("a clean report passes and an unusable one never does", t => {
  assert.equal(verdict(t, [], { exitCode: "0" }).status, 0)
  assert.notEqual(verdict(t, [], { exitCode: "2" }).status, 0)
  assert.notEqual(verdict(t, [], { exitCode: "3" }).status, 0)
  assert.notEqual(verdict(t, [], { exitCode: "" }).status, 0)
  assert.notEqual(verdict(t, [], { exitCode: "0", report: { total: 0 } }).status, 0)
  assert.notEqual(verdict(t, [dead("https://dead.example/")], { base: "missing-ref" }).status, 0)
})
