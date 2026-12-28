const assert = require("node:assert/strict")
const {spawnSync} = require("node:child_process")
const {createHash} = require("node:crypto")
const {mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync} = require("node:fs")
const {tmpdir} = require("node:os")
const {join} = require("node:path")
const test = require("node:test")
const {gzipSync} = require("node:zlib")

const repository = "chenrui333/homebrew-tap"
// Point at an old workflow snapshot to demonstrate the behavior regressions before the repair.
const workflow = readFileSync(process.env.PUBLISH_WORKFLOW || ".github/workflows/publish.yml", "utf8")
function stepDefinition(name) {
  return workflow.split(`      - name: ${name}\n`)[1].split("\n      - name: ")[0]
}
function stepScript(name) {
  const step = stepDefinition(name)
  const match = step.match(/^        run: (.*)\n?/m)
  if (!match) return null
  if (match[1] !== "|" && match[1] !== ">-") return match[1]
  return step.slice(match.index + match[0].length)
    .split("\n").map((line) => line.replace(/^          /, "")).join(match[1] === ">-" ? " " : "\n")
}

// Run real workflow shell against a stateful API/process fixture. Only mutations are mocked;
// the workflow itself decides whether upload, push, status and label side effects are reachable.
const fakeGh = `#!/usr/bin/env node
const {readFileSync, writeFileSync, appendFileSync} = require("node:fs")
const root = process.env.PUBLISH_TEST_DIR
const data = JSON.parse(readFileSync(root + "/fixture.json"))
const state = JSON.parse(readFileSync(root + "/state.json"))
const args = process.argv.slice(2)
const path = args.find(arg => arg.startsWith("repos/")) || ""
function reply(key, fallback) {
  const i = state.calls[key] || 0
  state.calls[key] = i + 1
  writeFileSync(root + "/state.json", JSON.stringify(state))
  appendFileSync(root + "/calls", key + "\\n")
  const sequence = data.responses[key]
  let value = sequence ? sequence[Math.min(i, sequence.length - 1)] : fallback
  if (value && value._error) { console.error("fixture API unavailable"); process.exit(1) }
  if (value && value._raw !== undefined) { process.stdout.write(value._raw); return }
  console.log(JSON.stringify(value))
}
if (args[0] === "pr" && args[1] === "checkout") {
  appendFileSync(root + "/effects", "checkout\\n")
} else if (state.writeErrors?.[args.includes("POST") ? "status" : args[args.indexOf("--add-label") + 1]] > 0) {
  state.writeErrors[args.includes("POST") ? "status" : args[args.indexOf("--add-label") + 1]] -= 1
  writeFileSync(root + "/state.json", JSON.stringify(state))
  console.error("fixture API unavailable")
  process.exit(1)
} else if (args[0] === "pr" && args[1] === "edit") {
  if (args[args.indexOf("--add-label") + 1] === "in progress") {
    if (data.reviewHoldError) { console.error("fixture hold unavailable"); process.exit(1) }
    appendFileSync(root + "/effects", "review-hold\\n")
  } else appendFileSync(root + "/effects", "label\\n")
} else if (args.includes("POST")) {
  appendFileSync(root + "/effects", "status\\n")
  console.log("{}")
} else if (args.includes("graphql")) {
  if (args.some(arg => arg.includes("pullRequests("))) reply("rivals", data.rivals)
  else reply("consumer", data.consumer)
} else if (path.endsWith("/pulls/11999")) {
  const pr = structuredClone(data.pr)
  if (state.pushed) pr.head.sha = data.pushedSha
  if (state.pushed && data.afterPushLabels) pr.labels = data.afterPushLabels
  reply("pr", pr)
} else if (path.includes("/commits/") && path.endsWith("/statuses")) {
  const sha = path.split("/commits/")[1].split("/")[0]
  reply("statuses", [data.statuses[sha] || []])
} else if (path.includes("/contents/")) {
  const [file, sha] = path.split("/contents/")[1].split("?ref=")
  const text = data.recipes?.[sha]?.[file]
  reply("recipe:" + sha, text && {
    type: "file", encoding: "base64", path: file, size: Buffer.byteLength(text), content: Buffer.from(text).toString("base64")
  })
} else if (path.includes("/commits/")) {
  const sha = path.split("/commits/")[1]
  reply("commit:" + sha, {sha, ...data.commits[sha] || {commit: {author: {name: "Rui Chen"}, message: "example 1.0"}, parents: []}})
} else if (path.includes("/issues/11999/comments")) {
  reply("comments", [data.comments])
} else if (path.includes("/actions/workflows/tests.yml/runs")) {
  const bottleHead = data.headRuns && path.includes("head_sha=" + data.pr.head.sha)
  const runs = bottleHead ? data.headRuns : data.sourceRuns
  reply(bottleHead ? "bottle-head-runs" : "runs", [{total_count: runs.length, workflow_runs: runs}])
} else {
  const match = path.match(/\\/actions\\/runs\\/(\\d+)(.*)/)
  if (!match) { console.error("Unexpected GitHub call: " + args.join(" ")); process.exit(99) }
  const [, id, suffix] = match
  if (suffix.startsWith("/artifacts")) reply("artifacts:" + id, [{total_count: data.artifacts.length, artifacts: data.artifacts}])
  else if (suffix.startsWith("/jobs")) reply("jobs:" + id, [{total_count: data.jobs.length, jobs: data.jobs}])
  else if (suffix.startsWith("/attempts/")) reply("attempt:" + id + ":" + suffix.split("/")[2], data.attempts[suffix.split("/")[2]] || null)
  else reply("run:" + id, data.sourceRuns.find(run => String(run.id) === id) || null)
}
`
const fakeCurl = `#!/usr/bin/env node
const {readFileSync, writeFileSync} = require("node:fs")
const data = JSON.parse(readFileSync(process.env.PUBLISH_TEST_DIR + "/fixture.json"))
const args = process.argv.slice(2)
const url = args.at(-1)
const config = readFileSync(0, "utf8").trim()
if (!args.includes("--config") || args.some(a => a.includes("fixture_token") || a.includes("registry-token"))) process.exit(2)
if (url === "https://ghcr.io/token") {
  if (config !== 'user = "chenrui333:fixture_token"' || data.denied) process.exit(22)
  const scope = args.find(a => a.startsWith("scope=repository:chenrui333/tap/"))
  if (!scope?.endsWith(":pull")) process.exit(2)
  console.log(JSON.stringify({token: "registry-token-" + scope.split(":")[1]}))
} else {
  const [package, digest] = url.split("https://ghcr.io/v2/")[1].split("/manifests/sha256:")
  if (config !== 'header = "Authorization: Bearer registry-token-' + package + '"' || !data.uploads[package]?.[digest]) process.exit(22)
  writeFileSync(args[args.indexOf("-o") + 1], data.uploads[package][digest])
}
`
const fakeGit = `#!/usr/bin/env node
const {readFileSync, writeFileSync, appendFileSync} = require("node:fs")
const root = process.env.PUBLISH_TEST_DIR
const data = JSON.parse(readFileSync(root + "/fixture.json"))
const state = JSON.parse(readFileSync(root + "/state.json"))
const args = process.argv.slice(2)
if (args.includes("ls-remote") && args.at(-1).startsWith("refs/pull/") && data.pullRefHead !== undefined) {
  if (data.pullRefHead) console.log(data.pullRefHead + "\\t" + args.at(-1))
} else if (args.includes("ls-remote")) console.log((data.branchHead || (state.pushed ? data.pushedSha : data.pr.head.sha)) + "\\trefs/heads/network-sandbox/example")
else if (args.includes("rev-parse")) console.log(state.uploaded ? data.pushedSha : data.pr.head.sha)
else if (args.includes("--show-current")) console.log(data.pr.head.ref)
else if (args.includes("reset")) appendFileSync(root + "/effects", "reset\\n")
else if (args.includes("push")) {
  state.pushed = true
  writeFileSync(root + "/state.json", JSON.stringify(state))
  appendFileSync(root + "/effects", "push\\n")
} else if (!args.includes("fetch")) process.exit(99)
`
const fakeBrew = `#!/usr/bin/env node
const {readFileSync, writeFileSync, appendFileSync} = require("node:fs")
const root = process.env.PUBLISH_TEST_DIR
const command = process.argv[2]
if (command === "pr-upload") {
  const state = JSON.parse(readFileSync(root + "/state.json"))
  const {readdirSync, rmSync} = require("node:fs")
  const failure = JSON.parse(readFileSync(root + "/fixture.json")).uploadErrors?.[state.uploads || 0]
  state.uploads = (state.uploads || 0) + 1
  if (failure) {
    // "commits" fails after the bottle commit, when bottles may already be in the registry.
    if (failure === "commits") state.uploaded = true
    writeFileSync(root + "/state.json", JSON.stringify(state))
    appendFileSync(root + "/effects", "upload-failed\\n")
    // brew bottle --merge deletes and replaces bottle files, and a partial image can remain.
    for (const file of readdirSync(".")) rmSync(file)
    require("node:fs").mkdirSync("partial-image")
    process.exit(1)
  }
  appendFileSync(root + "/uploaded-files", readdirSync(".").sort().join(" ") + "\\n")
  state.uploaded = true
  writeFileSync(root + "/state.json", JSON.stringify(state))
  appendFileSync(root + "/effects", "upload\\n")
  appendFileSync(root + "/upload-flags", process.argv.slice(3).filter(arg => !arg.startsWith("--root-url")).join(" ") + "\\n")
} else if (command === "pr-pull") {
  appendFileSync(root + "/effects", "pull\\n")
  const data = JSON.parse(readFileSync(root + "/fixture.json"))
  if (!data.omitBottlePath) appendFileSync(process.env.GITHUB_OUTPUT, "bottle_path=" + root + "/pr-pull-11999-retained\\n")
}
else process.exit(99)
`
const fakeSleep = `#!/bin/bash
echo "$1" >> "$PUBLISH_TEST_DIR/sleeps"
`
const parseOutputs = text => Object.fromEntries(text.trim().split("\n").filter(Boolean).map(line => line.split(/=(.*)/s).slice(0, 2)))
const runPages = runs => [{total_count: runs.length, workflow_runs: runs}]
function sourceRun(overrides = {}) {
  return {
    id: 42, workflow_id: 123, run_attempt: 1, status: "completed", conclusion: "success",
    head_sha: "a".repeat(40), head_branch: "network-sandbox/example",
    head_repository: {full_name: repository}, repository: {full_name: repository},
    event: "pull_request", path: ".github/workflows/tests.yml",
    created_at: "2026-11-08T00:00:00Z", run_started_at: "2026-11-08T00:00:00Z",
    ...overrides,
  }
}
function bottleArtifact(overrides = {}) {
  return {
    id: 100, name: "bottles_ubuntu-24.04", expired: false, size_in_bytes: 4096,
    created_at: "2026-11-08T00:03:00Z",
    expires_at: "2099-11-08T00:00:00Z",
    workflow_run: {id: 42, head_sha: "a".repeat(40), head_branch: "network-sandbox/example"},
    ...overrides,
  }
}
const failedArtifact = (overrides = {}) => bottleArtifact({
  id: 101, name: "failed-bottles_ubuntu-24.04", created_at: "2026-11-08T00:02:00Z", ...overrides,
})
function consumerResponse({sha = "a".repeat(40), runId = 42, workflowId = 123, suites} = {}) {
  return {data: {repository: {pullRequest: {commits: {nodes: [{commit: {
    oid: sha,
    checkSuites: suites || {
      totalCount: 1, pageInfo: {hasNextPage: false},
      nodes: [{status: "COMPLETED", workflowRun: {databaseId: runId, workflow: {databaseId: workflowId}}}],
    },
  }}]}}}}}
}

const rivalPull = (number, ...paths) => ({
  number, files: {pageInfo: {hasNextPage: false}, nodes: paths.map(path => ({path}))},
})
const rivalPages = (...pages) => pages.map(nodes => ({
  data: {repository: {pullRequests: {pageInfo: {hasNextPage: false}, nodes}}},
}))
const ownPull = rivalPull(11999, "Formula/h/hello.rb")
const bottleTag = "arm64_sonoma"
const bottleName = tag => `hello--2.12.2.${tag}.bottle.tar.gz`
const bottleBytes = gzipSync(Buffer.alloc(1024))
const otherBottleBytes = gzipSync(Buffer.alloc(1536))
const digest = bytes => createHash("sha256").update(bytes).digest("hex")
const bottleMetadata = (tag, name, bytes) => JSON.stringify({
  [`${repository}/hello`]: {
    formula: {path: "Formula/hello.rb", pkg_version: "2.12.2"},
    bottle: {
      root_url: "https://ghcr.io/v2/chenrui333/tap",
      rebuild: 0,
      tags: {[tag]: {local_filename: name, sha256: digest(bytes), cellar: ":any_skip_relocation"}},
    },
  },
})

function publicationFixture(overrides, options, execute) {
  const directory = mkdtempSync(join(tmpdir(), "publish-validation-"))
  try {
    const data = {
      pr: {
        state: "open", draft: false, merged_at: null,
        base: {ref: "main"},
        head: {ref: "network-sandbox/example", sha: "a".repeat(40), repo: {full_name: repository}},
        title: "example: add network sandbox",
        labels: [{name: "CI-no-bottles"}, {name: "pr-pull"}],
        user: {type: "User"},
        ...overrides,
      },
      statuses: {}, comments: [], commits: {},
      sourceRuns: [sourceRun()], artifacts: [bottleArtifact()], jobs: [], attempts: {},
      responses: {}, consumer: consumerResponse(), pushedSha: "b".repeat(40),
      rivals: rivalPages([ownPull, rivalPull(12000, "Formula/o/other.rb")]),
      ...options,
    }
    const bottlePath = join(directory, "pr-pull-11999-retained")
    if (!options.missingBottleDirectory) {
      mkdirSync(bottlePath)
      const files = {
        [`hello--2.12.2.${bottleTag}.bottle.json`]: bottleMetadata(bottleTag, bottleName(bottleTag), bottleBytes),
        [bottleName(bottleTag)]: bottleBytes,
        ...options.bottleFiles,
      }
      for (const [name, bytes] of Object.entries(files)) {
        if (bytes !== null) writeFileSync(join(bottlePath, name), bytes)
      }
      if (options.bottleSymlink) symlinkSync(join(directory, "fixture.json"), join(bottlePath, bottleName(bottleTag)))
    }
    writeFileSync(join(directory, "fixture.json"), JSON.stringify(data))
    writeFileSync(join(directory, "state.json"), JSON.stringify({calls: {}, writeErrors: options.writeErrors}))
    for (const file of ["calls", "effects", "sleeps", "upload-flags", "uploaded-files"]) writeFileSync(join(directory, file), "")
    for (const [file, source] of [["gh", fakeGh], ["git", fakeGit], ["brew", fakeBrew], ["sleep", fakeSleep], ["curl", fakeCurl]]) {
      writeFileSync(join(directory, file), source, {mode: 0o755})
    }
    const outputs = {}
    let subjects = []
    const run = (name) => {
      const definition = stepDefinition(name)
      const condition = definition.match(/^        if: (.*)$/m)?.[1]
      if (condition) {
        const expression = condition.replace(/steps\.([\w-]+)\.outputs\.([\w-]+)/g,
          (_, step, key) => JSON.stringify(outputs[step]?.[key] || ""))
          .replace(/github\.event_name/g, JSON.stringify(options.eventName || "pull_request_target"))
          .replace(/github\.event\.label\.name/g, JSON.stringify("pr-pull"))
        if (!Function(`return (${expression})`)()) return null
      }
      const output = join(directory, "output")
      writeFileSync(output, "")
      if (definition.includes("uses: actions/attest@")) {
        const input = definition.match(/subject-checksums: \$\{\{ steps\.([\w-]+)\.outputs\.([\w-]+) \}\}/)
        assert.ok(input, "signer must consume the qualification output")
        subjects = readFileSync(outputs[input[1]][input[2]], "utf8").trim().split("\n")
        if (options.attestError) return {status: 1, stdout: "", stderr: "fixture signer unavailable"}
        writeFileSync(join(directory, "effects"), "attest\n", {flag: "a"})
        return {status: 0, stdout: "", stderr: ""}
      }
      const details = outputs["pr-details"] || {}
      // Evaluate the workflow's own expression so the flag follows the event and the repair input.
      const repairUpload = definition.match(/^          REPAIR_UPLOAD: \$\{\{ (.*) \}\}$/m)?.[1]
        .replace(/github\.event_name/g, JSON.stringify(options.eventName || "pull_request_target"))
        .replace(/inputs\.repair/g, String(options.eventName === "workflow_dispatch" ? options.repair ?? true : null))
      const result = spawnSync("bash", ["-e", "-c", stepScript(name) || "git push"], {
        encoding: "utf8",
        timeout: 12000,
        cwd: definition.includes("working-directory: ${{ steps.pr-pull.outputs.bottle_path }}")
          ? outputs["pr-pull"].bottle_path : directory,
        env: {
          ...process.env,
          PATH: `${directory}:${process.env.PATH}`,
          PUBLISH_TEST_DIR: directory,
          PUBLISHED_HEAD_CONTEXT: "homebrew-tap/published-bottle-head",
          GITHUB_REPOSITORY: repository, GITHUB_REPOSITORY_OWNER: "chenrui333",
          GITHUB_EVENT_NAME: options.eventName || "pull_request_target",
          GITHUB_OUTPUT: output, PR: "11999", REPO_PATH: directory,
          RUNNER_TEMP: directory, BOTTLE_PATH: outputs["pr-pull"]?.bottle_path || "",
          EXPECTED_HEAD: details.expected_head || data.pr.head.sha,
          HEAD_BRANCH: details.head_branch || data.pr.head.ref,
          QUALIFIED_RUN_ID: details.qualified_run_id || "",
          QUALIFIED_RUN_ATTEMPT: details.qualified_run_attempt || "",
          PUBLISHED_HEAD: outputs["pr-upload"]?.published_head_sha || "",
          HOLD_PUBLISHED_HEAD: outputs["push-admission"]?.hold_published_head || "",
          VERIFIED_PUBLISHED_HEAD: details.published_head || "",
          LEGACY_MARKER_AUTHOR: details.legacy_marker_author || "",
          RECOVERY_SOURCE: details.recovery_source || "",
          RECOVERY_BOTTLES: details.recovery_bottles || "",
          BUILD_WINDOW: details.build_window || "",
          REPAIR_UPLOAD: repairUpload ? Function(`return (${repairUpload})`)() : "",
          GH_TOKEN: "fixture_token", BOT_TOKEN: "fixture-bot-token",
        },
      })
      assert.ifError(result.error)
      const text = readFileSync(output, "utf8")
      const id = definition.match(/^        id: (.*)$/m)?.[1]
      if (id) outputs[id] = parseOutputs(text)
      return {...result, output: text}
    }
    const result = execute(run)
    const lines = file => readFileSync(join(directory, file), "utf8").trim().split("\n").filter(Boolean)
    return {...result, outputs, subjects, effects: lines("effects"), calls: lines("calls"), sleeps: lines("sleeps").map(Number),
      uploadFlags: lines("upload-flags"), uploadedFiles: lines("uploaded-files")}
  } finally {
    rmSync(directory, {recursive: true, force: true})
  }
}

function validate(overrides = {}, options = {}) {
  return publicationFixture(overrides, options, run => run("Validate PR"))
}
function publish(overrides = {}, options = {}) {
  return publicationFixture(overrides, options, run => {
    let result
    for (const name of ["Validate PR", "Reconcile published bottle label", "Pull bottles",
      "Qualify retained bottles before publication", "Generate build provenance", "Upload bottles",
      "Fail a publication that uploaded nothing",
      "Verify PR branch unchanged before push", "Push commits", "Verify pushed bottle commit",
      "Mark PR with published bottle commits", "Record published bottle head"]) {
      const next = run(name)
      if (next) result = next
      if (result.status !== 0) break
    }
    return result
  })
}

test("queued no-bottles publication succeeds without mutations after the PR merges", () => {
  const result = validate({state: "closed", merged_at: "2026-10-03T15:48:09Z"})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.equal(result.output, "publish=false\nmerged=true\n")
})

test("queued bottle publication succeeds without mutations after the PR merges", () => {
  const result = validate({state: "closed", merged_at: "2026-10-03T19:03:05Z", labels: [{name: "pr-pull"}, {name: "CI-published-bottle-commits"}]})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.equal(result.output, "publish=false\nmerged=true\n")
})

test("open no-bottles publication remains a no-op", () => {
  const result = validate()
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.equal(result.output, "publish=false\nno_bottles=true\n")
})

for (const [name, overrides] of [
  ["closed unmerged PR", {state: "closed"}],
  ["merged fork", {state: "closed", merged_at: "2026-10-03T15:48:09Z", head: {ref: "example", sha: "a".repeat(40), repo: {full_name: "other/tap"}}}],
  ["merged PR targeting another base", {state: "closed", merged_at: "2026-10-03T15:48:09Z", base: {ref: "other"}}],
  ["draft PR", {draft: true}],
]) {
  test(`rejects ${name}`, () => {
    const result = validate(overrides)
    assert.equal(result.status, 1, result.stderr + result.stdout)
    assert.equal(result.output, "")
  })
}

const headSha = "a".repeat(40)
const bottlePr = {labels: [{name: "pr-pull"}]}
const publishedStatus = (login = "github-actions[bot]", state = "success") =>
  ({context: "homebrew-tap/published-bottle-head", state, creator: {login}})
const legacyMarker = (login, sha = headSha) =>
  ({user: {login}, body: `<!-- homebrew-tap: published-bottle-head ${sha} -->`})

function publishOutputs(result) {
  assert.equal(result.status, 0, result.stderr + result.stdout)
  const outputs = Object.fromEntries(result.output.trim().split("\n").map((line) => line.split(/=(.*)/s).slice(0, 2)))
  return {publish: outputs.publish, publishedHead: outputs.published_head, legacyAuthor: outputs.legacy_marker_author, recoverySource: outputs.recovery_source}
}

test("a published-bottle status on the current head makes publication a no-op without reading comments", () => {
  const result = validate(bottlePr, {statuses: {[headSha]: [publishedStatus()]}, comments: "not-json-if-read"})
  assert.deepEqual(publishOutputs(result), {publish: "false", publishedHead: headSha, legacyAuthor: "", recoverySource: undefined})
})

for (const author of ["github-actions[bot]", "chenrui333"]) {
  test(`a legacy ${author} comment marker on the current head is handed to reconcile for migration`, () => {
    const result = validate(bottlePr, {comments: [legacyMarker(author)]})
    assert.deepEqual(publishOutputs(result), {publish: "false", publishedHead: headSha, legacyAuthor: author, recoverySource: undefined})
  })
}

for (const [name, data] of [
  ["no published-bottle record", {}],
  ["a status from another creator", {statuses: {[headSha]: [publishedStatus("chenrui333")]}}],
  ["a superseded bot status", {statuses: {[headSha]: [publishedStatus(undefined, "failure"), publishedStatus()]}}],
  ["a status on an older head", {statuses: {["b".repeat(40)]: [publishedStatus()]}}],
  ["a legacy marker for an older head", {comments: [legacyMarker("github-actions[bot]", "b".repeat(40))]}],
  ["a legacy marker from another user", {comments: [legacyMarker("someone-else")]}],
]) {
  test(`publishes bottles with ${name}`, () => {
    const result = validate(bottlePr, data)
    assert.deepEqual(publishOutputs(result), {publish: "true", publishedHead: undefined, legacyAuthor: undefined, recoverySource: undefined})
  })
}

const sourceSha = "c".repeat(40)
const botEmail = "1589480+BrewTestBot@users.noreply.github.com"
const bottleCommit = (parent, overrides = {}) => ({
  commit: {
    author: {name: "BrewTestBot", email: botEmail},
    committer: {name: "BrewTestBot", email: botEmail, date: "2026-11-08T00:15:00Z"},
    message: "example: update 1.0.0 bottle.",
  },
  parents: [{sha: parent}],
  files: [{filename: "Formula/e/example.rb", status: "modified"}],
  ...overrides,
})
const sourceCommit = {commit: {...bottleCommit(sourceSha).commit, message: "example 1.0.0"}, parents: [{sha: "d".repeat(40)}]}
const testedRun = (overrides = {}) => sourceRun({head_sha: sourceSha, updated_at: "2026-11-08T00:10:00Z", ...overrides})
const mergeSha = "f".repeat(40)
const example = "Formula/e/example.rb"
const artifact = bottleArtifact({workflow_run: {...bottleArtifact().workflow_run, head_sha: sourceSha}})
const manifest = (file, revision = mergeSha) => JSON.stringify({
  schemaVersion: 2,
  annotations: {
    "org.opencontainers.image.revision": revision,
    "org.opencontainers.image.created": "2026-11-08T00:02:00Z",
    "org.opencontainers.image.source": `https://github.com/${repository}/blob/${revision}/${file}`,
  },
  manifests: [{annotations: {
    "org.opencontainers.image.ref.name": "1.0.0.arm64_tahoe",
    "sh.brew.bottle.digest": digest(bottleBytes),
  }}],
})
const recipe = index => `class Example < Formula
  desc "Old"

${index ? `  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "${digest(index)}"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "${digest(bottleBytes)}"
  end

` : ""}  def install
    bin.install "example"
  end
end
`
const original = recipe("old")
const index = manifest(example)
const updated = recipe(index)
const recovery = {
  commits: {
    [headSha]: bottleCommit(sourceSha), [sourceSha]: sourceCommit,
    [mergeSha]: {parents: [{sha: "d".repeat(40)}, {sha: sourceSha}]},
  },
  recipes: {[sourceSha]: {[example]: original}, [headSha]: {[example]: updated}},
  sourceRuns: [testedRun()], artifacts: [artifact], headRuns: [sourceRun()],
  uploads: {"chenrui333/tap/example": {[digest(index)]: index}},
}

test("a pinned upload from the tested PR merge recovers without publishing a second time", () => {
  const result = publish(bottlePr, recovery)
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["status", "label"])
})

test("a normal BrewTestBot version bump still publishes as a source", () => {
  assert.equal(publishOutputs(validate(bottlePr, {commits: {[headSha]: sourceCommit}})).publish, "true")
})

test("recovery verifies every updated and newly bottled formula down to the same source head", () => {
  const middle = "e".repeat(40)
  const lib = "Formula/lib/lib-x+cli@2.rb"
  const second = manifest(lib, sourceSha)
  const chain = {
    ...recovery,
    commits: {...recovery.commits, [middle]: bottleCommit(sourceSha), [headSha]: bottleCommit(middle, {
      commit: {...bottleCommit(middle).commit, message: "lib-x+cli@2: add 1.0.0 bottle."},
      files: [{filename: lib, status: "modified"}],
    })},
    recipes: {...recovery.recipes, [middle]: {[example]: updated, [lib]: recipe()}, [headSha]: {[lib]: recipe(second)}},
    uploads: {...recovery.uploads, "chenrui333/tap/lib-xxcli/2": {[digest(second)]: second}},
  }
  const result = publish(bottlePr, chain)
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["status", "label"])
  assertNotPublished(publish(bottlePr, {...chain, uploads: recovery.uploads}))
})

for (const [name, commit] of [
  ["a non-bot committer", bottleCommit(sourceSha, {commit: {...bottleCommit(sourceSha).commit, committer: {name: "Rui Chen", email: "rui@example.com"}}})],
  ["a non-bottle commit message", bottleCommit(sourceSha, {commit: {...bottleCommit(sourceSha).commit, message: "example: tweak"}})],
  ["extra changed files", bottleCommit(sourceSha, {files: [{filename: example, status: "modified"}, {filename: ".github/workflows/publish.yml", status: "modified"}]})],
  ["a merge commit", bottleCommit(sourceSha, {parents: [{sha: sourceSha}, {sha: mergeSha}]})],
]) {
  test(`a bottle-like head with ${name} cannot fall back to publishing its own green run`, () => {
    assertNotPublished(publish(bottlePr, {...recovery, commits: {...recovery.commits, [headSha]: commit}}))
  })
}

for (const [name, text] of [
  ["only the description changed", original.replace("Old", "New")],
  ["hidden change before the bottle block", updated.replace("Old", "New")],
  ["hidden change after the bottle block", updated.replace("bin.install", "system")],
  ["executable code inside the block", updated.replace("  end", '    system "false"\n  end')],
  ["ambiguous bottle blocks", updated + updated],
  ["a missing manifest pin", updated.replace(/^    manifest_sha256 .*\n/m, "")],
  ["a different registry", updated.replace("ghcr.io", "example.org")],
  ["a platform checksum not in the uploaded manifest", updated.replace(digest(bottleBytes), digest(otherBottleBytes))],
  ["missing formula content", null],
]) {
  test(`recovery refuses ${name} even with successful head CI`, () => {
    assertNotPublished(publish(bottlePr, {...recovery, recipes: {...recovery.recipes, [headSha]: {[example]: text}}}))
  })
}

for (const [name, options] of [
  ["an untested source head", {sourceRuns: []}],
  ["a tested run on another branch", {sourceRuns: [testedRun({head_branch: "other"})]}],
  ["a tested run from a fork", {sourceRuns: [testedRun({head_repository: {full_name: "other/tap"}})]}],
  ["a newer failed run", {sourceRuns: [testedRun(), testedRun({id: 43, conclusion: "failure"})]}],
  ["a newer in-progress rerun", {responses: {"run:42": [testedRun({run_attempt: 2, status: "in_progress", conclusion: null})]}}],
  ["a later green rerun", {sourceRuns: [testedRun({run_attempt: 2, updated_at: "2026-11-08T00:20:00Z"})]}],
  ["a green replacement run newer than the upload", {sourceRuns: [testedRun({created_at: "2026-11-08T00:04:00Z"})]}],
  ["an expired source artifact", {artifacts: [{...artifact, expired: true}]}],
  ["an artifact built for another head", {artifacts: [bottleArtifact()]}],
  ["a replacement after qualification", {responses: {runs: [runPages([testedRun()]), runPages([testedRun({id: 43})])]}}],
  ["a new attempt during recovery", {responses: {"run:42": [testedRun(), testedRun({run_attempt: 2})]}}],
  ["a rejected registry credential", {denied: true}],
  ["no uploaded manifest", {uploads: {}}],
  ["mismatched manifest bytes", {uploads: {"chenrui333/tap/example": {[digest(index)]: index + "\n"}}}],
  ["a merge built against a different PR head", {commits: {...recovery.commits, [mergeSha]: {parents: [{sha: sourceSha}, {sha: headSha}]}}}],
]) {
  test(`recovery fails closed without mutation for ${name}`, () => {
    assertNotPublished(publish(bottlePr, {...recovery, ...options}))
  })
}

const verifyScript = stepScript("Verify pushed bottle commit")
const pushedSha = "b".repeat(40)
const verifyGh = `#!/bin/bash
count="$(cat "$PUBLISH_TEST_DIR/pr-calls")"
echo $((count + 1)) > "$PUBLISH_TEST_DIR/pr-calls"
jq -ec --argjson i "$count" '.[$i] // .[-1] | if . == null then error("api down") else . end' "$PUBLISH_TEST_DIR/prs.json"
`
const verifyGit = `#!/bin/bash
printf '%s\\trefs/heads/network-sandbox/example\\n' "$(cat "$PUBLISH_TEST_DIR/branch-head")"
`
const verifySleep = `#!/bin/bash
exit 0
`
const prAt = (sha, overrides = {}) => ({
  state: "open",
  draft: false,
  base: {ref: "main"},
  head: {ref: "network-sandbox/example", sha, repo: {full_name: repository}},
  ...overrides,
})

function verify(prs, {branchHead = pushedSha} = {}) {
  const directory = mkdtempSync(join(tmpdir(), "publish-verify-"))
  try {
    writeFileSync(join(directory, "prs.json"), JSON.stringify(prs))
    writeFileSync(join(directory, "pr-calls"), "0")
    writeFileSync(join(directory, "branch-head"), branchHead)
    writeFileSync(join(directory, "gh"), verifyGh, {mode: 0o755})
    writeFileSync(join(directory, "git"), verifyGit, {mode: 0o755})
    writeFileSync(join(directory, "sleep"), verifySleep, {mode: 0o755})
    const result = spawnSync("bash", ["-e", "-c", verifyScript], {
      encoding: "utf8",
      env: {
        ...process.env,
        PATH: `${directory}:${process.env.PATH}`,
        PUBLISH_TEST_DIR: directory,
        GITHUB_REPOSITORY: repository,
        PR: "11999",
        PUBLISHED_HEAD: pushedSha,
        EXPECTED_HEAD: headSha,
        HEAD_BRANCH: "network-sandbox/example",
        HOLD_PUBLISHED_HEAD: "",
      },
    })
    return result
  } finally {
    rmSync(directory, {recursive: true, force: true})
  }
}

test("verification succeeds once the PR API reports the pushed bottle commit", () => {
  const result = verify([prAt(headSha), prAt(headSha), prAt(pushedSha)])
  assert.equal(result.status, 0, result.stderr + result.stdout)
})

test("verification accepts a lagging API head only while the branch ref matches the bottle head", () => {
  const result = verify([prAt(headSha)])
  assert.equal(result.status, 0, result.stderr + result.stdout)
})

for (const [name, prs, options] of [
  ["the branch ref moved past the pushed commit", [prAt(headSha)], {branchHead: "f".repeat(40)}],
  ["the PR API reports an unrelated head", [prAt("f".repeat(40))], {}],
  ["the PR API never answers", [null], {}],
  ["the PR was closed", [prAt(headSha, {state: "closed"})], {}],
  ["the PR became a draft", [prAt(headSha, {draft: true})], {}],
  ["the PR base changed", [prAt(headSha, {base: {ref: "other"}})], {}],
  ["the PR head repository changed", [prAt(headSha, {head: {ref: "network-sandbox/example", sha: headSha, repo: {full_name: "other/tap"}}})], {}],
]) {
  test(`verification fails when ${name}`, () => {
    const result = verify(prs, options)
    assert.equal(result.status, 1, result.stderr + result.stdout)
  })
}

function assertNotPublished(result) {
  assert.notEqual(result.status, 0, result.stderr + result.stdout)
  assert.ok(!result.calls.includes("bottle-head-runs"), "a rejected bottle must never be qualified as a fresh source")
  assert.notEqual(result.outputs["pr-details"]?.publish, "true")
  assert.deepEqual(result.effects, [])
}
const bottleSourcePr = (overrides = {}) => ({
  ...prAt(headSha), merged_at: null, title: "example: update 1.0.0",
  user: {type: "User"}, labels: [{name: "pr-pull"}], ...overrides,
})

test("withdrawn publication admission during recovery prevents status and label writes", () => {
  const responses = {pr: [bottleSourcePr(), bottleSourcePr({labels: []})]}
  assertNotPublished(publish(bottlePr, {...recovery, responses}))
})

test("a qualified current source head reaches upload, push, label and status publication", () => {
  const result = publish(bottlePr)
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
  assert.deepEqual(result.subjects, [`${digest(bottleBytes)}  ${bottleName(bottleTag)}`])
})

for (const [name, options, flags] of [
  ["a pr-pull label event", {}, "--debug"],
  ["a manual dispatch", {eventName: "workflow_dispatch"}, "--debug --warn-on-upload-failure"],
  ["a dispatch with repair off, as the sweep sends for a first publication", {eventName: "workflow_dispatch", repair: false}, "--debug"],
]) {
  test(`${name} uploads with "${flags}"`, () => {
    const result = publish(bottlePr, options)
    assert.equal(result.status, 0, result.stderr + result.stdout)
    assert.deepEqual(result.uploadFlags, [flags])
  })
}

test("provenance includes only metadata-backed retained bottles, including identical platform inputs for :all", () => {
  const tag = "sonoma"
  const result = publish(bottlePr, {bottleFiles: {
    [`hello--2.12.2.${tag}.bottle.json`]: bottleMetadata(tag, bottleName(tag), bottleBytes),
    [bottleName(tag)]: bottleBytes,
    [bottleName("all")]: otherBottleBytes,
    "unrelated.tar.gz": otherBottleBytes,
  }})
  assert.equal(result.status, 0, result.stderr)
  assert.deepEqual(result.subjects, [bottleTag, tag].map(tag => `${digest(bottleBytes)}  ${bottleName(tag)}`))
})

test("provenance follows the ordered metadata merge for a superseded formula tag", () => {
  const newerName = bottleName(bottleTag).replace(".bottle.", ".bottle.1.")
  const result = publish(bottlePr, {bottleFiles: {
    "hello--2.12.2.zz.bottle.json": bottleMetadata(bottleTag, newerName, otherBottleBytes),
    [newerName]: otherBottleBytes,
  }})
  assert.equal(result.status, 0, result.stderr)
  assert.deepEqual(result.subjects, [`${digest(otherBottleBytes)}  ${newerName}`])
})

test("a retained native universal bottle is an exact provenance subject", () => {
  const result = publish(bottlePr, {bottleFiles: {
    [`hello--2.12.2.${bottleTag}.bottle.json`]: null,
    "hello--2.12.2.all.bottle.json": bottleMetadata("all", bottleName("all"), otherBottleBytes),
    [bottleName("all")]: otherBottleBytes,
  }})
  assert.equal(result.status, 0, result.stderr)
  assert.deepEqual(result.subjects, [`${digest(otherBottleBytes)}  ${bottleName("all")}`])
})

for (const [name, options] of [
  ["a tampered bottle", {bottleFiles: {[bottleName(bottleTag)]: otherBottleBytes}}],
  ["a missing bottle", {bottleFiles: {[bottleName(bottleTag)]: null}}],
  ["a missing bottle directory", {missingBottleDirectory: true}],
  ["a missing bottle path output", {omitBottlePath: true}],
  ["a symlinked bottle", {bottleFiles: {[bottleName(bottleTag)]: null}, bottleSymlink: true}],
  ["a traversal in bottle metadata", {bottleFiles: {
    [`hello--2.12.2.${bottleTag}.bottle.json`]: bottleMetadata(bottleTag, `../${bottleName(bottleTag)}`, bottleBytes),
  }}],
]) {
  test(`${name} blocks attestation and upload`, () => {
    const result = publish(bottlePr, options)
    assert.notEqual(result.status, 0)
    assert.deepEqual(result.subjects, [])
    assert.deepEqual(result.effects, ["pull"])
  })
}

test("an attestation failure blocks upload", () => {
  const result = publish(bottlePr, {attestError: true})
  assert.notEqual(result.status, 0)
  assert.deepEqual(result.effects, ["pull"])
})

for (const conclusion of ["failure", "cancelled", "timed_out", "neutral", "skipped"]) {
  test(`pr-pull cannot publish a source run whose conclusion is ${conclusion}`, () => {
    assertNotPublished(publish(bottlePr, {sourceRuns: [sourceRun({conclusion})]}))
  })
}

for (const [name, sourceRuns] of [
  ["no tests workflow", []],
  ["an older source SHA", [sourceRun({head_sha: sourceSha})]],
  ["another branch", [sourceRun({head_branch: "other"})]],
  ["a fork head", [sourceRun({head_repository: {full_name: "other/tap"}})]],
  ["another workflow repository", [sourceRun({repository: {full_name: "other/tap"}})]],
  ["a push event", [sourceRun({event: "push"})]],
  ["another workflow path", [sourceRun({path: ".github/workflows/cask-tests.yml"})]],
  ["a queued run", [sourceRun({status: "queued", conclusion: null})]],
  ["an older success before a newer failure", [
    sourceRun(), sourceRun({id: 43, created_at: "2026-11-08T01:00:00Z", conclusion: "failure"}),
  ]],
  ["a newer failed rerun attempt", [sourceRun({run_attempt: 2, conclusion: "failure"})]],
]) {
  test(`source qualification fails closed with ${name}`, () => {
    assertNotPublished(publish(bottlePr, {sourceRuns}))
  })
}

for (const [name, response] of [
  ["a missing run collection", [{total_count: 0}]],
  ["a truncated run page", [{total_count: 2, workflow_runs: [sourceRun()]}]],
  ["a duplicated run page", [{total_count: 2, workflow_runs: [sourceRun(), sourceRun()]}]],
  ["inconsistent run totals", [{total_count: 1, workflow_runs: [sourceRun()]}, {total_count: 2, workflow_runs: []}]],
  ["an API pagination failure", {_error: true}],
  ["malformed JSON", {_raw: '{"total_count":'}],
]) {
  test(`source qualification rejects ${name} before pulling or uploading`, () => {
    assertNotPublished(publish(bottlePr, {responses: {runs: [response]}}))
  })
}

test("the direct run API cannot hide a failed latest attempt behind a stale successful list entry", () => {
  assertNotPublished(publish(bottlePr, {responses: {
    "run:42": [sourceRun({run_attempt: 2, conclusion: "failure"})],
  }}))
})

for (const [name, artifacts] of [
  ["a real failed-bottles artifact beside successful bottles", [failedArtifact(), bottleArtifact()]],
  ["an expired failure artifact from the same attempt", [failedArtifact({expired: true}), bottleArtifact()]],
  ["an expired bottle artifact", [bottleArtifact({expired: true})]],
  ["an elapsed expiry date despite a stale expired=false flag", [bottleArtifact({expires_at: "2026-01-01T00:00:00Z"})]],
  ["a missing expiry date", [bottleArtifact({expires_at: undefined})]],
  ["ambiguous newest artifacts of one name", [bottleArtifact(), bottleArtifact({id: 105})]],
  ["missing bottle artifacts", []],
  ["logs only", [bottleArtifact({name: "logs_ubuntu-24.04"})]],
  ["a missing expiry flag", [bottleArtifact({expired: undefined})]],
  ["an empty partial artifact", [bottleArtifact({size_in_bytes: 0})]],
  ["an unparseable creation time", [bottleArtifact({created_at: null})]],
  ["another run's artifact", [bottleArtifact({workflow_run: {id: 41, head_sha: headSha, head_branch: "network-sandbox/example"}})]],
  ["another head's artifact", [bottleArtifact({workflow_run: {id: 42, head_sha: sourceSha, head_branch: "network-sandbox/example"}})]],
]) {
  test(`source qualification rejects ${name}`, () => {
    assertNotPublished(publish(bottlePr, {artifacts}))
  })
}

for (const [name, pages] of [
  ["a missing artifact collection", [{total_count: 0}]],
  ["a truncated artifact page", [{total_count: 2, artifacts: [bottleArtifact()]}]],
  ["a duplicate artifact ID", [{total_count: 2, artifacts: [bottleArtifact(), bottleArtifact()]}]],
  ["inconsistent artifact page totals", [{total_count: 1, artifacts: [bottleArtifact()]}, {total_count: 2, artifacts: []}]],
  ["a failed artifact API", {_error: true}],
]) {
  test(`source qualification rejects ${name}`, () => {
    assertNotPublished(publish(bottlePr, {responses: {"artifacts:42": [pages]}}))
  })
}

test("a failure on a later complete artifact page still blocks upload", () => {
  assertNotPublished(publish(bottlePr, {responses: {
    "artifacts:42": [[
      {total_count: 2, artifacts: [bottleArtifact()]},
      {total_count: 2, artifacts: [failedArtifact()]},
    ]],
  }}))
})

test("complete paginated source and bottle responses qualify the newest matching run", () => {
  const otherRun = sourceRun({id: 41, head_branch: "other"})
  const otherBottle = bottleArtifact({id: 102, name: "bottles_macos-15"})
  const result = publish(bottlePr, {responses: {
    runs: [[{total_count: 2, workflow_runs: [otherRun]}, {total_count: 2, workflow_runs: [sourceRun()]}]],
    "artifacts:42": [[{total_count: 2, artifacts: [bottleArtifact()]}, {total_count: 2, artifacts: [otherBottle]}]],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

const rerun = (attempt = 2) => sourceRun({
  run_attempt: attempt, run_started_at: `2026-11-08T0${attempt - 1}:00:00Z`,
})
const rebuiltBottle = bottleArtifact({id: 103, created_at: "2026-11-08T01:03:00Z"})
const attemptData = {
  2: rerun(2),
  3: rerun(3),
}

test("a clean later rerun supersedes only its platform's older failed-bottles artifact", () => {
  const result = publish(bottlePr, {
    sourceRuns: [rerun()], attempts: attemptData,
    artifacts: [failedArtifact(), bottleArtifact(), rebuiltBottle,
      bottleArtifact({id: 104, name: "bottles_macos-15"})],
  })
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

test("a third label-only attempt preserves the second attempt's clean rebuild recovery", () => {
  const result = publish(bottlePr, {
    sourceRuns: [rerun(3)], attempts: attemptData,
    artifacts: [failedArtifact(), rebuiltBottle],
  })
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

for (const [name, artifacts] of [
  ["a label-only rerun that did not rebuild failed bottles", [failedArtifact(), bottleArtifact()]],
  ["a rebuild of a different platform", [failedArtifact(), bottleArtifact(),
    bottleArtifact({id: 104, name: "bottles_macos-15", created_at: "2026-11-08T01:03:00Z"})]],
  ["a fresh failure uploaded before that attempt's partial successful bottles", [
    failedArtifact({created_at: "2026-11-08T01:02:00Z"}), rebuiltBottle,
  ]],
]) {
  test(`an old failure is not cleared by ${name}`, () => {
    assertNotPublished(publish(bottlePr, {sourceRuns: [rerun()], attempts: attemptData, artifacts}))
  })
}

test("missing attempt metadata cannot turn an old failure into a clean rebuild", () => {
  assertNotPublished(publish(bottlePr, {sourceRuns: [rerun()], artifacts: [failedArtifact(), rebuiltBottle]}))
})

const reportingRun = sourceRun({status: "in_progress", conclusion: null})
const reportingJobs = [
  {id: 1, name: "tap-syntax", status: "completed", conclusion: "success"},
  {id: 2, name: "set-environment", status: "completed", conclusion: "success"},
  {id: 3, name: "build-formula (ubuntu-24.04)", status: "completed", conclusion: "success"},
  {id: 4, name: "formula-conclusion", status: "completed", conclusion: "success"},
  {id: 5, name: "label-pr", status: "in_progress", conclusion: null},
].map(job => ({run_id: 42, run_attempt: 1, ...job}))

test("fresh pr-pull waits for label-pr terminal reporting, then revalidates and publishes", () => {
  const result = publish(bottlePr, {jobs: reportingJobs, responses: {
    runs: [runPages([reportingRun]), runPages([reportingRun]), runPages([sourceRun()])],
    "run:42": [reportingRun, reportingRun, sourceRun()],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

test("a queued formula conclusion can finish after label admission before publication", () => {
  const jobs = reportingJobs.map(job => job.name === "formula-conclusion"
    ? {...job, status: "queued", conclusion: null}
    : job)
  const result = publish(bottlePr, {jobs, responses: {
    runs: [runPages([reportingRun]), runPages([reportingRun]), runPages([sourceRun()])],
    "run:42": [reportingRun, reportingRun, sourceRun()],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

// Tests run 47077335579 behind failed publish run 47139508597: label-pr had finished and
// formula-conclusion waited 12 minutes for a runner, so GitHub reported the run itself as queued.
const queuedTailRun = sourceRun({status: "queued", conclusion: null})
const queuedTailJobs = reportingJobs.map(job => ({
  ...job,
  ...(job.name === "label-pr" && {status: "completed", conclusion: "success"}),
  ...(job.name === "formula-conclusion" && {status: "queued", conclusion: null}),
}))

test("a run reported as queued while formula-conclusion awaits a runner is still the reporting tail", () => {
  const result = publish(bottlePr, {jobs: queuedTailJobs, responses: {
    runs: [runPages([queuedTailRun]), runPages([queuedTailRun]), runPages([sourceRun()])],
    "run:42": [queuedTailRun, queuedTailRun, sourceRun()],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

test("a run reported as queued cannot admit a matrix job that still waits for a runner", () => {
  const jobs = queuedTailJobs.map(job => job.id === 3 ? {...job, status: "queued", conclusion: null} : job)
  const result = publish(bottlePr, {sourceRuns: [queuedTailRun], jobs})
  assertNotPublished(result)
  assert.deepEqual(result.sleeps, [])
})

test("an in-progress label-only rerun inherits successful builds without inheriting the old label failure", () => {
  const active = sourceRun({run_attempt: 2, status: "in_progress", conclusion: null})
  const complete = sourceRun({run_attempt: 2})
  const jobs = [
    ...reportingJobs.map(job => job.name === "label-pr"
      ? {...job, status: "completed", conclusion: "failure"}
      : job),
    {...reportingJobs[4], id: 6, run_attempt: 2},
  ]
  const result = publish(bottlePr, {jobs, responses: {
    runs: [runPages([active]), runPages([complete])],
    "run:42": [active, complete],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

test("a newer failed rebuild cannot inherit an earlier successful matrix result", () => {
  const active = sourceRun({run_attempt: 2, status: "in_progress", conclusion: null})
  const jobs = [
    ...reportingJobs.map(job => job.name === "label-pr"
      ? {...job, status: "completed", conclusion: "success"}
      : job),
    {...reportingJobs[2], id: 6, run_attempt: 2, conclusion: "failure"},
    {...reportingJobs[4], id: 7, run_attempt: 2},
  ]
  assertNotPublished(publish(bottlePr, {sourceRuns: [active], jobs}))
})

// Publish run 52088614224: formula-conclusion waited 22 minutes for a runner.
test("publication survives a formula conclusion that waits 22 minutes for a runner", () => {
  const waited = sleeps => sleeps.reduce((sum, seconds) => sum + seconds, 0)
  const active = Array(12).fill(queuedTailRun)
  const result = publish(bottlePr, {jobs: queuedTailJobs, responses: {
    runs: [...active, sourceRun()].map(run => runPages([run])),
    "run:42": [...active, sourceRun()],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.ok(waited(result.sleeps) >= 22 * 60, `${result.sleeps}`)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

test("git gives up on slow transfers only while setting up Homebrew, never during a push", () => {
  assert.match(workflow.split("      - name: Set up Homebrew\n")[1].split("\n      - name: ")[0], /GIT_HTTP_LOW_SPEED_TIME: 60/)
  assert.equal(workflow.split("GIT_HTTP_LOW_SPEED_TIME:").length, 2)
})

test("waiting for label-pr is bounded and never publishes a run that stays active", () => {
  const result = publish(bottlePr, {sourceRuns: [reportingRun], jobs: reportingJobs})
  assertNotPublished(result)
  assert.equal(result.status, 1, result.stderr + result.stdout)
})

for (const [name, jobs] of [
  ["an unfinished matrix", reportingJobs.map(job => job.id === 3 ? {...job, status: "in_progress", conclusion: null} : job)],
  ["a queued matrix", reportingJobs.map(job => job.id === 3 ? {...job, status: "queued", conclusion: null} : job)],
  ["a failed matrix", reportingJobs.map(job => job.id === 3 ? {...job, conclusion: "failure"} : job)],
  ["a failed label-pr job", reportingJobs.map(job => job.id === 5 ? {...job, status: "completed", conclusion: "failure"} : job)],
  ["a skipped label-pr job", reportingJobs.map(job => job.id === 5 ? {...job, status: "completed", conclusion: "skipped"} : job)],
]) {
  test(`the label transition wait cannot admit ${name}`, () => {
    const result = publish(bottlePr, {sourceRuns: [reportingRun], jobs})
    assertNotPublished(result)
    assert.deepEqual(result.sleeps, [])
  })
}

test("a partial latest-jobs response is not evidence of a label-pr-only transition", () => {
  const result = publish(bottlePr, {sourceRuns: [reportingRun], responses: {
    "jobs:42": [[{total_count: 6, jobs: reportingJobs}]],
  }})
  assertNotPublished(result)
  assert.deepEqual(result.sleeps, [])
})

for (const [name, options, message] of [
  ["a failed source run", {sourceRuns: [sourceRun({conclusion: "failure"})]},
    /^::error::Tests run 42 attempt 1 is completed\/failure: /m],
  ["an unfinished matrix",
    {sourceRuns: [reportingRun], jobs: reportingJobs.map(job => job.id === 3 ? {...job, status: "queued", conclusion: null} : job)},
    /^::error::Tests run 42 attempt 1 has unfinished or unsuccessful jobs[^\n]*\n(?:.*\n)*build-formula \(ubuntu-24\.04\) \(attempt 1\): queued\/null$/m],
  ["a source run that never reports success", {sourceRuns: [queuedTailRun], jobs: queuedTailJobs},
    /^::error::Timed out waiting for tests run 42 /m],
  ["a PR that loses pr-pull during the wait", {sourceRuns: [reportingRun], jobs: reportingJobs, responses: {
    pr: [bottleSourcePr(), bottleSourcePr({labels: []})],
  }}, /^::error::PR #11999 changed state, head or labels while waiting for source CI\.$/m],
  ["an unsuperseded failed-bottles artifact", {artifacts: [failedArtifact(), bottleArtifact()]},
    /^::error::A failed-bottles artifact of tests run 42 was not superseded /m],
]) {
  test(`source qualification names its rejection of ${name}`, () => {
    const result = validate(bottlePr, options)
    assert.equal(result.status, 1, result.stderr + result.stdout)
    assert.match(result.stdout, message)
  })
}

test("a changed source head during the label-pr wait fails closed", () => {
  assertNotPublished(publish(bottlePr, {sourceRuns: [reportingRun], jobs: reportingJobs, responses: {
    pr: [bottleSourcePr(), bottleSourcePr({head: {...prAt(sourceSha).head}})],
  }}))
})

test("a hold added during the label-pr wait is a successful no-op", () => {
  const result = publish(bottlePr, {sourceRuns: [reportingRun], jobs: reportingJobs, responses: {
    pr: [bottleSourcePr(), bottleSourcePr({labels: [{name: "pr-pull"}, {name: "in progress"}]})],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.equal(result.outputs["pr-details"].held, "true")
  assert.deepEqual(result.effects, [])
})

for (const eventName of ["pull_request_target", "workflow_dispatch"]) {
  test(`${eventName} respects an existing hold without reconciling or publishing`, () => {
    const result = publish({labels: [{name: "pr-pull"}, {name: "in progress"}]}, {
      eventName, statuses: {[headSha]: [publishedStatus()]},
    })
    assert.equal(result.status, 0, result.stderr + result.stdout)
    assert.equal(result.outputs["pr-details"].held, "true")
    assert.deepEqual(result.effects, [])
    assert.deepEqual(result.calls, ["pr"])
  })
}

test("a hold added after validation prevents attestation, upload and all later mutations", () => {
  const result = publish(bottlePr, {responses: {
    pr: [bottleSourcePr(), bottleSourcePr({labels: [{name: "pr-pull"}, {name: "in progress"}]})],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull"])
  assert.deepEqual(result.subjects, [])
})

test("a hold added after upload prevents push, publication labels and published-head status", () => {
  const result = publish(bottlePr, {responses: {
    pr: [bottleSourcePr(), bottleSourcePr(), bottleSourcePr({labels: [{name: "pr-pull"}, {name: "in progress"}]})],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload"])
})

for (const [name, changed] of [
  ["a changed source head", bottleSourcePr({head: prAt(sourceSha).head})],
  ["a closed PR", bottleSourcePr({state: "closed"})],
  ["a draft PR", bottleSourcePr({draft: true})],
  ["a changed base", bottleSourcePr({base: {ref: "other"}})],
  ["removed pr-pull admission", bottleSourcePr({labels: []})],
]) {
  for (const phase of ["before upload", "before push"]) {
    test(`${name} ${phase} blocks the next publication side effect`, () => {
      const prs = phase === "before upload" ? [bottleSourcePr(), changed] : [bottleSourcePr(), bottleSourcePr(), changed]
      const result = publish(bottlePr, {responses: {pr: prs}})
      assert.notEqual(result.status, 0, result.stderr + result.stdout)
      assert.deepEqual(result.effects, phase === "before upload" ? ["pull"] : ["pull", "attest", "upload"])
    })
  }
}

for (const [name, changed] of [
  ["a new run", sourceRun({id: 43, created_at: "2026-11-08T01:00:00Z"})],
  ["a new rerun attempt", sourceRun({run_attempt: 2})],
  ["a failed latest run", sourceRun({conclusion: "failure"})],
]) {
  test(`${name} after validation cannot upload the earlier artifacts`, () => {
    const result = publish(bottlePr, {responses: {runs: [runPages([sourceRun()]), runPages([changed])]}})
    assert.notEqual(result.status, 0, result.stderr + result.stdout)
    assert.deepEqual(result.effects, ["pull"])
  })
}

test("a rerun appearing in direct run metadata just before upload also blocks publication", () => {
  const result = publish(bottlePr, {responses: {"run:42": [sourceRun(), sourceRun({run_attempt: 2})]}})
  assert.notEqual(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull"])
})

test("a branch ref that disagrees with the source head prevents upload", () => {
  const result = publish(bottlePr, {branchHead: sourceSha})
  assert.notEqual(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull"])
})

const checkout = options => publicationFixture(bottlePr, options, run => {
  const admitted = run("Validate PR")
  return admitted.status === 0 ? run("Checkout PR branch") : admitted
})

test("checkout accepts a lost refs/pull head while the same-repository branch matches the source head", () => {
  const result = checkout({pullRefHead: ""})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["checkout"])
  assert.match(result.stdout, /::warning::refs\/pull\/11999\/head is missing/)
})

for (const [name, options] of [
  ["a refs/pull head that moved off the source head", {pullRefHead: sourceSha}],
  ["a lost refs/pull head whose branch moved off the source head", {pullRefHead: "", branchHead: sourceSha}],
  ["a branch that moved while refs/pull still lags on the source head", {pullRefHead: headSha, branchHead: sourceSha}],
]) {
  test(`checkout rejects ${name}`, () => {
    const result = checkout(options)
    assert.equal(result.status, 1, result.stderr + result.stdout)
    assert.match(result.stdout, /Unexpected change in target branch/)
  })
}

test("a hold added to an already-published head prevents reconciliation mutations", () => {
  const result = publish(bottlePr, {statuses: {[headSha]: [publishedStatus()]}, responses: {
    pr: [bottleSourcePr(), bottleSourcePr({labels: [{name: "pr-pull"}, {name: "in progress"}]})],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, [])
})

test("manual source publication still requires the current pr-pull admission label", () => {
  assertNotPublished(publish({labels: []}, {eventName: "workflow_dispatch"}))
})

test("an open fork cannot enter trusted source qualification or publication", () => {
  assertNotPublished(publish({head: {...prAt(headSha).head, repo: {full_name: "other/tap"}}, ...bottlePr}))
})

test("no-bottles publication remains a no-op without source qualification", () => {
  const result = publish()
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, [])
  assert.deepEqual(result.calls, ["pr"])
})

test("a newer non-PR workflow cannot supply partial artifacts behind an older green PR run", () => {
  assertNotPublished(publish(bottlePr, {sourceRuns: [
    sourceRun(), sourceRun({id: 43, event: "workflow_dispatch", created_at: "2026-11-08T01:00:00Z"}),
  ]}))
})

test("a partial newer run record cannot be silently skipped in favor of an older success", () => {
  assertNotPublished(publish(bottlePr, {sourceRuns: [
    sourceRun(), sourceRun({id: 43, created_at: undefined}),
  ]}))
})

test("a later clean rebuild can recover an expired failure artifact without trusting expired bottles", () => {
  const result = publish(bottlePr, {
    sourceRuns: [rerun()], attempts: attemptData,
    artifacts: [failedArtifact({expired: true, expires_at: "2026-01-01T00:00:00Z"}), rebuiltBottle],
  })
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "label", "status"])
})

for (const [name, response] of [
  ["another run selected by Homebrew's check-suite ordering", consumerResponse({runId: 41})],
  ["a truncated first-100 check-suite connection", consumerResponse({suites: {
    totalCount: 101, pageInfo: {hasNextPage: true},
    nodes: [{status: "COMPLETED", workflowRun: {databaseId: 42, workflow: {databaseId: 123}}}],
  }})],
  ["an incomplete check-suite node list", consumerResponse({suites: {
    totalCount: 2, pageInfo: {hasNextPage: false},
    nodes: [{status: "COMPLETED", workflowRun: {databaseId: 42, workflow: {databaseId: 123}}}],
  }})],
  ["a different PR source head", consumerResponse({sha: sourceSha})],
  ["a different tests workflow ID", consumerResponse({workflowId: 124})],
  ["an active consumer check suite", consumerResponse({suites: {
    totalCount: 1, pageInfo: {hasNextPage: false},
    nodes: [{status: "IN_PROGRESS", workflowRun: {databaseId: 42, workflow: {databaseId: 123}}}],
  }})],
  ["partial GraphQL data with errors", {...consumerResponse(), errors: [{message: "partial result"}]}],
  ["an unavailable GraphQL API", {_error: true}],
]) {
  test(`${name} prevents upload even when REST qualification succeeded`, () => {
    const result = publish(bottlePr, {responses: {consumer: [response]}})
    assert.notEqual(result.status, 0, result.stderr + result.stdout)
    assert.deepEqual(result.effects, ["pull"])
  })
}

for (const [name, rivals, message] of [
  ["another pr-pull PR for the formula", rivalPages([ownPull, rivalPull(12000, "Formula/h/hello.rb")]), /same formula: #12000\./],
  ["a rival on a later page", rivalPages([ownPull], [rivalPull(12001, "README.md", "Formula/h/hello.rb")]), /same formula: #12001\./],
  ["a PR list that misses this PR", rivalPages([rivalPull(12000, "Formula/o/other.rb")]), /Could not verify/],
  ["a truncated file list", rivalPages([ownPull, {number: 12000, files: {pageInfo: {hasNextPage: true}, nodes: []}}]), /Could not verify/],
  ["a partial PR list", [{...rivalPages([ownPull])[0], errors: [{message: "partial"}]}], /Could not verify/],
  ["an unavailable PR list", {_error: true}, /Could not verify/],
]) {
  test(`${name} prevents attestation and upload`, () => {
    const result = publish(bottlePr, {rivals})
    assert.equal(result.status, 1, result.stderr + result.stdout)
    assert.match(result.stdout, message)
    assert.deepEqual(result.effects, ["pull"])
  })
}

// Evaluates the workflow's own concurrency key.
function publishGroup({event_name, event = {}, inputs = {}}) {
  const expression = workflow.match(/^  group: \$\{\{ (.*) \}\}$/m)[1]
  return Function("github", "inputs", "format", `return (${expression.replace(/github\.event\./g, "github.event?.")
    .replace(/\?\.(label|pull_request)\./g, "?.$1?.")})`)(
    {event_name, event, run_id: 42}, inputs, (template, value) => template.replace("{0}", value))
}

test("a PR's label event and dispatch share one queue that no other PR waits in", () => {
  const labeled = number => ({event_name: "pull_request_target", event: {label: {name: "pr-pull"}, pull_request: {number}}})
  assert.equal(publishGroup(labeled(11999)), "brew-pr-pull-11999")
  assert.equal(publishGroup({event_name: "workflow_dispatch", inputs: {pr_number: 11999}}), "brew-pr-pull-11999")
  assert.equal(publishGroup(labeled(12000)), "brew-pr-pull-12000")
  assert.equal(publishGroup({...labeled(11999), event: {label: {name: "go"}, pull_request: {number: 11999}}}), "brew-pr-pull-skip-42")
  // Without these a second run of the PR would cancel the first or drop a waiting one.
  assert.match(workflow, /^  cancel-in-progress: false\n  queue: max$/m)
})

const reviewHoldPr = {labels: [{name: "pr-pull"}, {name: "CI-hold-published-head"}]}

test("opt-in review holds the pushed bottle head before recording publication success", () => {
  const result = publish(reviewHoldPr)
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "review-hold", "label", "status"])
})

test("a failed post-push review hold cannot advertise the bottle head as published", () => {
  const result = publish(reviewHoldPr, {reviewHoldError: true})
  assert.notEqual(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push"])
})

test("the pre-push review requirement survives lagging labels after the push", () => {
  const result = publish(reviewHoldPr, {afterPushLabels: [{name: "pr-pull"}]})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "review-hold", "label", "status"])
})

test("a recovered bottle head is held before its missing published status is restored", () => {
  const result = publish(reviewHoldPr, recovery)
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["review-hold", "status", "label"])
})

test("a failed recovery review hold cannot restore the published status or label", () => {
  const result = publish(reviewHoldPr, {...recovery, reviewHoldError: true})
  assert.notEqual(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, [])
})

test("a PR title with a shell metacharacter is rejected with an annotation", () => {
  const result = validate({title: "example: add; network sandbox"})
  assert.equal(result.status, 1, result.stderr + result.stdout)
  assert.match(result.stdout, /^::error::PR title contains a character rejected for shell safety \(\$, backtick or ;\): rename the PR and re-dispatch publish$/m)
  assert.doesNotMatch(result.stdout, /add; network/)
})

const published = ["pull", "attest", "upload", "push", "label", "status"]

test("a read that fails for a while delays a publication without repeating any write", () => {
  const unavailable = {_error: true}
  const result = publish(bottlePr, {responses: {
    // Validation, the check before upload and the check before push each lose their first reads.
    pr: [unavailable, unavailable, bottleSourcePr(), unavailable, bottleSourcePr(),
      ...Array(5).fill(unavailable), bottleSourcePr(), {...bottleSourcePr(), head: prAt(pushedSha).head}],
    consumer: [unavailable, consumerResponse()],
  }})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, published)
  assert.deepEqual(result.sleeps, [15, 45, 15, 15, 15, 45, 120, 300, 600])
})

test("labels and the published status are repeated until GitHub accepts them", () => {
  const result = publish(reviewHoldPr, {writeErrors: {"in progress": 2, "CI-published-bottle-commits": 1, status: 3}})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload", "push", "review-hold", "label", "status"])
})

test("an upload that failed before the bottle commit starts over from the same bottles", () => {
  const result = publish(bottlePr, {uploadErrors: ["before", "before"]})
  assert.equal(result.status, 0, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload-failed", "reset", "upload-failed", "reset", ...published.slice(2)])
  assert.deepEqual(result.uploadedFiles, [`${`hello--2.12.2.${bottleTag}.bottle.json`} ${bottleName(bottleTag)}`])
  assert.deepEqual(result.sleeps, [30, 120])
})

test("an upload that keeps failing before the bottle commit gives up", () => {
  const result = publish(bottlePr, {uploadErrors: ["before", "before", "before"]})
  assert.equal(result.status, 1, result.stderr + result.stdout)
  assert.ok(!result.effects.includes("upload") && !result.effects.includes("push"))
  assert.match(result.stdout, /before it uploaded anything/)
  assert.deepEqual(result.outputs["pr-upload"], {nothing_uploaded: "true"})
})

test("each refused schema download is retried for two minutes", () => {
  // curl waits 1, 2, 4, ... seconds between its retries.
  const retries = Number(stepDefinition("Upload bottles").match(/^          HOMEBREW_CURL_RETRIES: (\d+)$/m)[1])
  assert.ok(2 ** retries - 1 >= 120 && 2 ** retries - 1 <= 300)
})

test("an upload that failed after the bottle commit is never repeated", () => {
  const result = publish(bottlePr, {uploadErrors: ["commits"]})
  assert.equal(result.status, 1, result.stderr + result.stdout)
  assert.deepEqual(result.effects, ["pull", "attest", "upload-failed"])
  assert.deepEqual(result.outputs["pr-upload"], {})
})

test("a failure after the bottle commit of the last try is not reported as clean", () => {
  const result = publish(bottlePr, {uploadErrors: ["before", "before", "commits"]})
  assert.equal(result.status, 1, result.stderr + result.stdout)
  assert.deepEqual(result.outputs["pr-upload"], {})
})
