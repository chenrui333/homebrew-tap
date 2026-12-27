const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { createHash } = require("node:crypto")
const { mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

const workflow = readFileSync(join(__dirname, "../workflows/formula-merge.yml"), "utf8")
const script = name => workflow.split(`      - name: ${name}\n`)[1]
  .split("\n      - name:")[0].split("        run: |\n")[1].replace(/^ {10}/gm, "")
const head = "a".repeat(40)
const manifest = '{"schemaVersion":2,"manifests":[]}'
const digest = createHash("sha256").update(manifest).digest("hex")

function qualify(t, options = {}, step = "Verify uploaded first-publish manifest with registry credentials") {
  const cwd = mkdtempSync(join(tmpdir(), "published-bottle-"))
  t.after(() => rmSync(cwd, { recursive: true, force: true }))
  const filename = "Formula/f/foo@2.rb"
  const output = join(cwd, "output")
  writeFileSync(output, "")
  writeFileSync(join(cwd, "requests"), "")
  writeFileSync(join(cwd, "fixture.json"), JSON.stringify({
    status: "added", filename, head, digest, manifest, package: "foo/2",
    labels: ["pr-pull", "CI-published-bottle-commits"],
    state: "open", owner: "chenrui333/homebrew-tap", published: true, history: ["pr-pull"], reviews: [],
    recipe: `  bottle do\n    root_url "https://ghcr.io/v2/chenrui333/tap"\n    manifest_sha256 "${digest}"\n  end\n`,
    ...options,
  }))
  const fake = `#!/usr/bin/env node
const { appendFileSync, readFileSync, writeFileSync } = require("node:fs")
const { basename } = require("node:path")
const f = JSON.parse(readFileSync("fixture.json"))
const argv = process.argv.slice(2)
if (basename(process.argv[1]) === "gh") {
  const endpoint = argv.find(arg => arg.startsWith("repos/"))
  if (argv[1] === "checks") {
    if (f.holdDuringChecks) {
      f.labels.push("CI-hold-published-head")
      writeFileSync("fixture.json", JSON.stringify(f))
    }
    console.log(JSON.stringify(["tap-syntax", "formula-conclusion"].map(name => ({name, bucket:"pass"}))))
  } else if (argv[1] === "merge") {
    appendFileSync("requests", "merge " + argv[argv.indexOf("--match-head-commit") + 1] + "\\n")
    if (f.holdDuringRetry) {
      console.error("GraphQL: Base branch was modified.")
      process.exit(1)
    }
  } else if (endpoint.endsWith("/issues/1/events?per_page=100")) {
    if (f.historyFails) process.exit(1)
    console.log(JSON.stringify([f.history.map((name, index) =>
      ({ event: "labeled", label: { name }, created_at: "2026-12-26T1" + index + ":00:00Z" }))]))
  } else if (endpoint.endsWith("/commits/" + f.head + "/statuses?per_page=100")) {
    console.log(JSON.stringify([f.reviews.map(created_at => ({ context: "homebrew-tap/final-review", state: "success",
      creator: { login: "chenrui333", type: "User" }, created_at }))]))
  } else if (endpoint.endsWith("/pulls/1")) console.log(JSON.stringify({state:f.state,draft:false,base:{ref:"main"},head:{sha:f.head,repo:{full_name:f.owner}},labels:f.labels.map(name=>({name}))}))
  else if (endpoint.endsWith("/files")) console.log(JSON.stringify([[{ filename: f.filename, status: f.status }]]))
  else if (endpoint.endsWith("/statuses")) console.log(JSON.stringify([f.published ? [{ context:"homebrew-tap/published-bottle-head", creator:{login:"github-actions[bot]"},state:"success" }] : []]))
  else if (endpoint.endsWith("/contents/" + f.filename + "?ref=" + f.head)) console.log(Buffer.from(f.recipe).toString("base64"))
  else process.exit(2)
} else if (basename(process.argv[1]) === "sleep" && f.holdDuringRetry) {
  f.labels.push("CI-hold-published-head")
  writeFileSync("fixture.json", JSON.stringify(f))
} else if (basename(process.argv[1]) === "curl") {
  const endpoint = argv.at(-1)
  const config = readFileSync(0,"utf8").trim()
  appendFileSync("requests", endpoint + "\\n")
  if (!argv.includes("--config") || argv.some(a => a.includes("ghp_fixture") || a.includes("registry-token"))) process.exit(2)
  if (endpoint === "https://ghcr.io/token") {
    // Simulate a private package: only authenticated requests can get a pull token.
    if (!argv.includes("scope=repository:chenrui333/tap/" + f.package + ":pull") || config !== 'user = "chenrui333:ghp_fixture"') process.exit(22)
    if (f.denied) process.exit(22)
    console.log(JSON.stringify({ token: "registry-token" }))
  } else if (endpoint === "https://ghcr.io/v2/chenrui333/tap/" + f.package + "/manifests/sha256:" + f.digest &&
      config === 'header = "Authorization: Bearer registry-token"') {
    if (f.missing) process.exit(22)
    writeFileSync(argv[argv.indexOf("-o") + 1], f.manifest)
  } else process.exit(2)
}
`
  for (const name of ["gh", "curl", "sleep"]) writeFileSync(join(cwd, name), fake, { mode: 0o755 })
  const result = spawnSync("bash", ["-c", script(step)], {
    cwd, encoding: "utf8", timeout: 12000,
    env: { ...process.env, PATH: `${cwd}:${process.env.PATH}`, GITHUB_OUTPUT: output,
      GITHUB_REPOSITORY: "chenrui333/homebrew-tap", GITHUB_REPOSITORY_OWNER: "chenrui333",
      GH_TOKEN: "ghp_fixture", PR_NUMBER: "1", EXPECTED_HEAD_SHA: head,
      GITHUB_WORKSPACE: join(__dirname, "../.."), REQUIRE_FINAL_REVIEW: options.requireAll ? "true" : "",
      EVENT_HEAD_SHA: head, EVENT_HEAD_BRANCH: "", PUBLISHED_HEAD_CONTEXT: "homebrew-tap/published-bottle-head",
      NO_BOTTLES: options.noBottles ? "true" : "false" },
  })
  assert.equal(result.status, options.historyFails ? 1 : 0, result.stderr)
  return { output: readFileSync(output, "utf8"), requests: readFileSync(join(cwd, "requests"), "utf8"), log: result.stdout }
}

test("private first publication qualifies with an authenticated exact manifest, without an anonymous probe", (t) => {
  const result = qualify(t)
  assert.equal(result.output, "new_formula=true\navailable=true\n")
  assert.match(result.requests, /foo\/2\/manifests\/sha256:/)
  assert.doesNotMatch(result.log, /ghp_fixture|registry-token/)
})

test("normalizes plus signs and version suffixes in GHCR package names", (t) => {
  const result = qualify(t, { filename: "Formula/f/foo+bar@2.rb", package: "fooxbar/2" })
  assert.match(result.output, /available=true/)
  assert.match(result.requests, /fooxbar\/2\/manifests\/sha256:/)
})

test("the lib shard qualifies lib formulae without admitting other nested or mismatched paths", t => {
  const result = qualify(t, { filename: "Formula/lib/lib-x.rb", package: "lib-x" })
  assert.match(result.output, /available=true/)
  assert.match(result.requests, /lib-x\/manifests\/sha256:/)
  for (const filename of ["Formula/lib/foo.rb", "Formula/lib/extra/lib-x.rb", "Formula/other/lib-x.rb"]) {
    const rejected = qualify(t, { filename })
    assert.doesNotMatch(rejected.output, /available=true/)
    assert.equal(rejected.requests, "")
  }
})

test("failed registry authentication, missing upload or mismatched bytes cannot qualify", (t) => {
  for (const options of [{ denied: true }, { missing: true }, { manifest: '{"schemaVersion":2}' }]) {
    assert.doesNotMatch(qualify(t, options).output, /available=true/)
  }
})

test("new formula needs bottle metadata and cannot use no-bottles", (t) => {
  for (const options of [{ recipe: "" }, { noBottles: true }]) {
    const result = qualify(t, options)
    assert.doesNotMatch(result.output, /available=true/)
    assert.equal(result.requests, "")
  }
})

test("existing-formula metadata gate remains unchanged", (t) => {
  const result = qualify(t, { recipe: "", status: "modified" })
  assert.equal(result.output, "available=true\n")
  assert.equal(result.requests, "")
})

test("source-only, unreported upload, fork, or explicitly held PR cannot enter the published-head gate", (t) => {
  const step = "Resolve and validate formula PR"
  assert.match(qualify(t, {}, step).output, /eligible=true/)
  for (const options of [{ labels: ["new formula"] }, { labels: ["pr-pull"] }, { published: false },
    { owner: "other/tap" }, { labels: ["pr-pull", "CI-published-bottle-commits", "in progress"] },
    { labels: ["pr-pull", "CI-published-bottle-commits", "CI-hold-published-head"] },
    { labels: ["pr-pull", "CI-no-bottles", "CI-hold-published-head"], published: false }]) {
    assert.doesNotMatch(qualify(t, options, step).output, /eligible=true/)
  }
})

test("the merge controller respects review holds added during checks or retry backoff", t => {
  const step = "Merge formula PR with a merge commit"
  const labels = ["pr-pull", "CI-published-bottle-commits", "CI-no-fail-fast"]
  assert.equal(qualify(t, { labels }, step).requests, `merge ${head}\n`)
  assert.equal(qualify(t, { labels, holdDuringChecks: true }, step).requests, "")
  assert.equal(qualify(t, { labels, holdDuringRetry: true }, step).requests, `merge ${head}\n`)
  const noBottles = { labels: ["pr-pull", "CI-no-bottles", "CI-no-fail-fast"], published: false }
  assert.equal(qualify(t, noBottles, step).requests, `merge ${head}\n`)
  assert.equal(qualify(t, { ...noBottles, holdDuringChecks: true }, step).requests, "")
})

test("the merge controller needs a review of this head once the PR was held, whatever its labels are now", t => {
  const once = ["CI-hold-published-head", "pr-pull"]
  for (const labels of [["pr-pull", "CI-published-bottle-commits", "CI-no-fail-fast"], ["pr-pull", "CI-no-bottles", "CI-no-fail-fast"]]) {
    for (const [options, merges] of [
      [{}, true], [{ requireAll: true }, false], [{ historyFails: true }, false], [{ history: once }, false],
      [{ history: once, reviews: ["2026-12-26T09:00:00Z"] }, false], [{ history: once, reviews: ["2026-12-26T12:00:00Z"] }, true],
      // The label itself still holds a reviewed head.
      [{ history: once, reviews: ["2026-12-26T12:00:00Z"], labels: [...labels, "CI-hold-published-head"] }, false],
      [{ history: once, reviews: ["2026-12-26T12:00:00Z"], labels: [...labels, "in progress"] }, false],
    ]) {
      const fixture = { labels, ...options }
      const name = JSON.stringify(fixture)
      assert.equal(/eligible=true/.test(qualify(t, fixture, "Resolve and validate formula PR").output), merges, name)
      assert.equal(qualify(t, fixture, "Merge formula PR with a merge commit").requests, merges ? `merge ${head}\n` : "", name)
    }
  }
})

test("the review policy comes from the default branch, before any step uses it", () => {
  const checkout = workflow.split("      - name: Check out trusted review policy\n")[1].split("\n      - name:")[0]
  assert.match(checkout, /^          ref: \$\{\{ github\.event\.repository\.default_branch \}\}$/m)
  assert.ok(workflow.indexOf("Check out trusted review policy") < workflow.indexOf("Resolve and validate formula PR"))
})

test("first-publication gate still controls the normal exact-head merge", () => {
  assert.match(workflow, /if: steps\.validate\.outputs\.eligible == 'true' && steps\.bottle-access\.outputs\.available == 'true'/)
  assert.doesNotMatch(workflow, /first-bottle\.py merge|outputs\.first_bottle/)
  assert.match(script("Merge formula PR with a merge commit"), /--match-head-commit "\$EXPECTED_HEAD_SHA"/)
})
