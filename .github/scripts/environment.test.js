const assert = require("node:assert/strict")
const {spawnSync} = require("node:child_process")
const {existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync} = require("node:fs")
const {tmpdir} = require("node:os")
const {join} = require("node:path")
const test = require("node:test")

const environment = require("./environment.js")

const repository = "chenrui333/homebrew-tap"

const bottleCommitEmail = "1589480+BrewTestBot@users.noreply.github.com"
const authorCommit = {
  message: "watchfiles 1.3.1",
  author: {email: "rui@chenrui.dev"},
  committer: {email: "rui@chenrui.dev"},
}
const bottleCommit = {
  message: "watchfiles: update 1.3.1 bottle.",
  author: {email: bottleCommitEmail},
  committer: {email: bottleCommitEmail},
}

async function runEnvironment({
  formulaFile,
  eventName = "pull_request",
  formulaDetect = {testing_formulae: "watchfiles", added_formulae: "", deleted_formulae: ""},
  labels = [],
  eventLabels = labels,
  headSha = "a".repeat(40),
  commitStatuses = {},
  headRef = "change-formula",
  headRepository = repository,
  headCommit = authorCommit,
  publication = [],
  mergeGroup,
  groupCommits = [],
  queuedLabels = {},
  inputs,
}) {
  const outputs = new Map()
  const apiCalls = []
  const sleeps = []
  // The first pulls.get reads the labels; each later one advances to the next published PR state.
  let current = {labels, commitStatuses, headSha}
  const listCommitStatusesForRef = async ({ref}) => {
    apiCalls.push("repos.listCommitStatusesForRef")
    return current.commitStatuses[ref] ?? []
  }
  const github = {
    rest: {
      git: {
        getCommit: async ({commit_sha}) => {
          apiCalls.push("git.getCommit")
          assert.equal(commit_sha, headSha)
          return {data: headCommit}
        },
      },
      pulls: {
        get: async ({pull_number}) => {
          apiCalls.push("pulls.get")
          if (eventName === "merge_group") {
            return {data: {labels: (queuedLabels[pull_number] ?? []).map((name) => ({name}))}}
          }
          if (sleeps.length && publication.length) current = {...current, ...publication.shift()}
          return {data: {labels: current.labels.map((name) => ({name})), head: {sha: current.headSha}}}
        },
        listFiles: async () => {
          apiCalls.push("pulls.listFiles")
          return {data: formulaFile ? [{filename: formulaFile}] : []}
        },
      },
      repos: {
        listCommitStatusesForRef,
        compareCommitsWithBasehead: async ({basehead}) => {
          apiCalls.push("repos.compareCommitsWithBasehead")
          const [base, head] = basehead.split("...")
          assert.equal(head, mergeGroup.head_sha)
          // base_sha is the previous queue entry, so that range holds only this entry's own merge.
          if (base === mergeGroup.base_sha) return {data: {commits: groupCommits.slice(-1)}}
          assert.equal(base, "main")
          return {data: {commits: groupCommits}}
        },
      },
    },
    paginate: async (method, params) => {
      if (method === listCommitStatusesForRef) return listCommitStatusesForRef(params)
      apiCalls.push("paginate")
      return formulaFile ? [{filename: formulaFile}] : []
    },
  }
  const context = {
    eventName,
    issue: {number: 1},
    repo: {owner: repository.split("/")[0], repo: repository.split("/")[1]},
    payload: {
      pull_request: {head: {sha: headSha, ref: headRef, repo: {full_name: headRepository}}, labels: eventLabels.map((name) => ({name}))},
      merge_group: mergeGroup,
      inputs,
    },
  }
  const core = {
    setOutput: (name, value) => outputs.set(name, value),
  }

  await environment({github, context, core}, formulaDetect, {
    sleep: async (ms) => { sleeps.push(ms) },
    publication_wait_ms: 30_000,
    publication_poll_ms: 10_000,
  })
  return {outputs, apiCalls, sleeps}
}

const runners = (outputs, name) => JSON.parse(outputs.get(name)).map(({runner}) => runner)

// The builds that start at once, then those that wait for a passing Linux build.
async function buildWaves(formulaFile) {
  const {outputs} = await runEnvironment({formulaFile})
  return [runners(outputs, "build-matrix"), runners(outputs, "macos-matrix")]
}

const buildMatrix = async (formulaFile) => (await buildWaves(formulaFile)).flat()

test("a cross-platform pull request defers its macOS builds behind Linux", async () => {
  assert.deepEqual(await buildWaves("Formula/w/watchfiles.rb"), [
    ["ubuntu-24.04", "ubuntu-24.04-arm"],
    ["macos-26", "macos-15"],
  ])
})

test("a macOS-only formula builds on macOS at once", async () => {
  assert.deepEqual(await buildWaves("Formula/c/ctxmv.rb"), [["macos-26", "macos-15"], []])
})

test("a Linux-only formula defers nothing", async () => {
  assert.deepEqual(await buildWaves("Formula/a/amdtop.rb"), [["ubuntu-24.04", "ubuntu-24.04-arm"], []])
})

test("does not generate obsolete formula macOS runners", async () => {
  const matrices = await Promise.all([
    buildMatrix("Formula/w/watchfiles.rb"),
    buildMatrix("Formula/c/ctxmv.rb"),
    buildMatrix("Formula/a/amdtop.rb"),
  ])
  const runners = matrices.flat()

  assert.equal(runners.includes("macos-14"), false)
  assert.equal(runners.includes("macos-15-intel"), false)
})

const queuedMergeGroup = {
  base_ref: "refs/heads/main",
  base_sha: "b".repeat(40),
  head_sha: "c".repeat(40),
  head_ref: `refs/heads/gh-readonly-queue/main/pr-12-${"b".repeat(40)}`,
}

test("merge_group skips PR file lookups and uses the full supported formula matrix", async () => {
  const {outputs, apiCalls} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    eventName: "merge_group",
    mergeGroup: queuedMergeGroup,
    formulaDetect: {
      testing_formulae: "watchfiles",
      added_formulae: "",
      deleted_formulae: "",
    },
  })

  assert.equal(apiCalls.some((call) => call === "pulls.listFiles" || call === "paginate"), false)
  assert.deepEqual(JSON.parse(outputs.get("build-matrix")).map(({runner}) => runner), [
    "macos-26",
    "macos-15",
    "ubuntu-24.04",
    "ubuntu-24.04-arm",
  ])
  assert.equal(outputs.get("macos-matrix"), "[]")
  assert.match(outputs.get("test-bot-formulae-args"), /--testing-formulae=watchfiles/)
})

test("merge_group with no detected formulae is syntax-only", async () => {
  const {outputs, apiCalls} = await runEnvironment({
    eventName: "merge_group",
    mergeGroup: queuedMergeGroup,
    formulaDetect: {
      testing_formulae: "",
      added_formulae: "",
      deleted_formulae: "",
    },
  })

  assert.deepEqual(apiCalls, [])
  assert.equal(outputs.get("syntax-only"), "true")
})

test("pull request with no detected formulae does not build the full tap", async () => {
  const {outputs} = await runEnvironment({
    formulaDetect: {
      testing_formulae: "",
      added_formulae: "",
      deleted_formulae: "",
    },
  })

  assert.equal(outputs.get("syntax-only"), "true")
})

test("manual dispatch builds on Linux unless it asks for macOS", async () => {
  const waves = async (inputs) => {
    const {outputs, apiCalls} = await runEnvironment({eventName: "workflow_dispatch", inputs})
    assert.deepEqual(apiCalls, [])
    return [runners(outputs, "build-matrix"), runners(outputs, "macos-matrix")]
  }

  const linux = ["ubuntu-24.04", "ubuntu-24.04-arm"]
  assert.deepEqual(await waves({formulae: "chenrui333/tap/hello", macos: "false"}), [linux, []])
  assert.deepEqual(await waves({formulae: "chenrui333/tap/hello", macos: "true"}), [linux, ["macos-26", "macos-15"]])
})

function publishedStatus({state = "success", login = "github-actions[bot]", context = "homebrew-tap/published-bottle-head"} = {}) {
  return {context, state, creator: {login}}
}

async function publishedBottleRun({headSha = "a".repeat(40), commitStatuses}) {
  const {outputs, apiCalls} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    labels: ["CI-published-bottle-commits"],
    headSha,
    commitStatuses,
  })
  return {syntaxOnly: outputs.get("syntax-only"), apiCalls}
}

test("a published-bottle status on the pull request head makes it syntax-only", async () => {
  const headSha = "a".repeat(40)
  const {syntaxOnly, apiCalls} = await publishedBottleRun({headSha, commitStatuses: {[headSha]: [publishedStatus()]}})

  assert.equal(syntaxOnly, "true")
  assert.equal(apiCalls.includes("repos.listCommitStatusesForRef"), true)
})

test("a published-bottle status on an older commit does not skip a newer pull request head", async () => {
  const {syntaxOnly} = await publishedBottleRun({
    headSha: "b".repeat(40),
    commitStatuses: {["a".repeat(40)]: [publishedStatus()]},
  })

  assert.equal(syntaxOnly, "false")
})

for (const [name, status] of [
  ["another creator", publishedStatus({login: "chenrui333"})],
  ["a pending state", publishedStatus({state: "pending"})],
  ["a failure state", publishedStatus({state: "failure"})],
  ["another context", publishedStatus({context: "homebrew-tap/other"})],
]) {
  test(`a published-bottle status with ${name} does not skip the pull request head`, async () => {
    const headSha = "a".repeat(40)
    const {syntaxOnly} = await publishedBottleRun({headSha, commitStatuses: {[headSha]: [status]}})

    assert.equal(syntaxOnly, "false")
  })
}

test("a newer non-success bot status supersedes an older published-bottle status", async () => {
  const headSha = "a".repeat(40)
  const {syntaxOnly} = await publishedBottleRun({
    headSha,
    commitStatuses: {[headSha]: [publishedStatus({state: "error"}), publishedStatus()]},
  })

  assert.equal(syntaxOnly, "false")
})

test("a published-bottle status is ignored without the published-bottle label", async () => {
  const headSha = "a".repeat(40)
  const {outputs, apiCalls} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    headSha,
    commitStatuses: {[headSha]: [publishedStatus()]},
  })

  assert.equal(outputs.get("syntax-only"), "false")
  assert.equal(apiCalls.includes("repos.listCommitStatusesForRef"), false)
})

async function bottleHeadRun({headCommit = bottleCommit, labels = [], commitStatuses = {}, publication = []} = {}) {
  const {outputs, apiCalls, sleeps} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    headCommit,
    labels,
    commitStatuses,
    publication,
  })
  return {syntaxOnly: outputs.get("syntax-only"), apiCalls, sleeps}
}

const published = (headSha = "a".repeat(40)) =>
  ({labels: ["CI-published-bottle-commits"], commitStatuses: {[headSha]: [publishedStatus()]}})

test("a bottle commit head waits for publication to be recorded and then is syntax-only", async () => {
  const {syntaxOnly, sleeps} = await bottleHeadRun({publication: [{}, published()]})

  assert.equal(syntaxOnly, "true")
  assert.deepEqual(sleeps, [10_000, 10_000])
})

test("a bottle commit head re-reads labels instead of trusting the stale event payload", async () => {
  const headSha = "a".repeat(40)
  const {syntaxOnly} = await bottleHeadRun({
    commitStatuses: {[headSha]: [publishedStatus()]},
    publication: [{labels: ["CI-published-bottle-commits"]}],
  })

  assert.equal(syntaxOnly, "true")
})

test("a bottle commit head with an existing label still waits for its own published status", async () => {
  const {syntaxOnly, sleeps} = await bottleHeadRun({
    labels: ["CI-published-bottle-commits"],
    publication: [published()],
  })

  assert.equal(syntaxOnly, "true")
  assert.deepEqual(sleeps, [10_000])
})

for (const [name, state] of [
  ["is never recorded", {}],
  ["is labeled without a head status", {labels: ["CI-published-bottle-commits"]}],
  ["has a status but no label", {commitStatuses: {["a".repeat(40)]: [publishedStatus()]}}],
  ["has a status only on another commit", published("b".repeat(40))],
]) {
  test(`a bottle commit head whose publication ${name} falls back to the full build after the wait`, async () => {
    const {syntaxOnly, sleeps} = await bottleHeadRun({publication: [state]})

    assert.equal(syntaxOnly, "false")
    assert.deepEqual(sleeps, [10_000, 10_000, 10_000])
  })
}

test("a bottle commit head stops waiting when the pull request head moves", async () => {
  const newerHead = "b".repeat(40)
  const {syntaxOnly, sleeps} = await bottleHeadRun({publication: [{...published(newerHead), headSha: newerHead}]})

  assert.equal(syntaxOnly, "false")
  assert.deepEqual(sleeps, [10_000])
})

for (const [name, headCommit] of [
  ["an ordinary formula commit", authorCommit],
  ["a bottle subject from another author", {...bottleCommit, author: {email: "rui@chenrui.dev"}}],
  ["a bottle subject from another committer", {...bottleCommit, committer: {email: "rui@chenrui.dev"}}],
  ["a bottle-like subject with extra text", {...bottleCommit, message: "watchfiles: update 1.3.1 bottle.\n\nCo-authored-by: someone"}],
]) {
  test(`${name} does not wait for bottle publication`, async () => {
    const {syntaxOnly, apiCalls, sleeps} = await bottleHeadRun({headCommit, publication: [published()]})

    assert.equal(syntaxOnly, "false")
    assert.deepEqual(sleeps, [])
    assert.equal(apiCalls.filter((call) => call === "pulls.get").length, 1)
  })
}

test("a pull request already skipping builds does not inspect the head commit", async () => {
  const {outputs, apiCalls} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    labels: ["CI-syntax-only"],
    headCommit: bottleCommit,
  })

  assert.equal(outputs.get("syntax-only"), "true")
  assert.deepEqual(apiCalls.filter((call) => call !== "paginate"), ["pulls.get"])
})

test("ordinary pull requests still run the formula build path", async () => {
  const {outputs} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
  })

  assert.equal(outputs.get("syntax-only"), "false")
})

test("same-repository autobump pull requests disable matrix fail-fast before the label is applied", async () => {
  const {outputs} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    headRef: "bump-watchfiles-1.3.1",
  })

  assert.equal(outputs.get("fail-fast"), "false")
})

test("autobump pull requests from forks keep the default matrix fail-fast", async () => {
  const {outputs} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    headRef: "bump-watchfiles-1.3.1",
    headRepository: "fork/homebrew-tap",
  })

  assert.equal(outputs.get("fail-fast"), "true")
})

// Evaluates the workflow's own job conditions and conclusion script over the results of earlier jobs.
const workflow = readFileSync(join(__dirname, "../workflows/tests.yml"), "utf8")
const jobText = (name) => workflow.split(`\n  ${name}:\n`)[1].split(/\n  [\w-]+:\n/)[0]

function jobRuns(name, needs, {event = "pull_request", cancelled = false} = {}) {
  const condition = jobText(name).match(/^    if: [|>]-?\n((?: {6,}.*\n)+)/m)[1]
    .replace(/needs\.([\w-]+)\.(outputs\.)?([\w-]+)/g, 'need("$1", "$3")')
  const repo = {full_name: repository}
  const github = {event_name: event, repository, event: {pull_request: {head: {repo}}}}
  return Boolean(new Function("need", "github", "cancelled", "always", `return (${condition.trim()})`)(
    (job, key) => needs[job]?.[key] ?? "", github, () => cancelled, () => true,
  ))
}

function conclude(needs) {
  const [declarations, body] = jobText("conclusion").split("        env:\n")[1].split("        run: |\n")
  const env = Object.fromEntries([...declarations.matchAll(/(\w+): \$\{\{ needs\.([\w-]+)\.(?:outputs\.)?([\w-]+) \}\}/g)]
    .map(([, variable, job, key]) => [variable, needs[job]?.[key] ?? ""]))
  return spawnSync("bash", ["--noprofile", "--norc", "-e", "-c", body.replace(/^ {10}/gm, "")], {env: {PATH: process.env.PATH, ...env}}).status === 0
}

// passed is what build-formula reports when at least one of its builds passed.
async function formulaCi(formulaFile, build, macos, options = {}) {
  const {outputs} = await runEnvironment({formulaFile, ...options})
  const needs = {
    "tap-syntax": {result: "success"},
    "set-environment": {result: "success", ...Object.fromEntries(outputs)},
  }
  const built = jobRuns("build-formula", needs)
  needs["build-formula"] = built ? build : {result: "skipped"}
  const ranMacos = jobRuns("build-formula-macos", needs)
  needs["build-formula-macos"] = {result: ranMacos ? macos : "skipped"}
  return {built, ranMacos, green: conclude(needs), labeled: jobRuns("label-pr", needs)}
}

// Computes the macOS skips for changes to the first formula of a small tap.
async function macosSkips(t, tap, options = {}) {
  const workspace = mkdtempSync(join(tmpdir(), "environment-"))
  t.after(() => rmSync(workspace, {recursive: true, force: true}))
  for (const [name, body] of Object.entries(tap)) {
    const directory = join(workspace, "Formula", name[0])
    mkdirSync(directory, {recursive: true})
    writeFileSync(join(directory, `${name}.rb`), `class X < Formula\n${body}\nend\n`)
  }
  const [name] = Object.keys(tap)
  const previous = process.env.GITHUB_WORKSPACE
  process.env.GITHUB_WORKSPACE = workspace
  const {outputs} = await runEnvironment({formulaFile: `Formula/${name[0]}/${name}.rb`, ...options}).finally(() => {
    if (previous === undefined) delete process.env.GITHUB_WORKSPACE
    else process.env.GITHUB_WORKSPACE = previous
  })
  return {test: outputs.get("macos-skip-test"), dependents: outputs.get("macos-skip-dependents")}
}

test("deferred macOS builds skip the test of a formula without platform-specific code", async (t) => {
  assert.deepEqual(await macosSkips(t, {alpha: "  # OS.mac? is only mentioned here", beta: '  depends_on "go" => :build'}),
    {test: "true", dependents: "true"})
})

test("comments and bottle tags do not require repeating portable tests", async (t) => {
  const alpha = `  # uses_from_macos, RUBY_PLATFORM, on_ventura
  bottle do
    sha256 arm64_ventura: "${"a".repeat(64)}"
    sha256 x86_64_linux: "${"b".repeat(64)}"
  end
  depends_on "xz"`
  assert.equal((await macosSkips(t, {alpha})).test, "true")
})

for (const code of ["  on_macos do\n  end", "  bin.install \"x\" if OS.mac?", "    return if OS.linux? && ENV[\"CI\"]",
  "  odie if MacOS.version < 15", "  depends_on macos: :sonoma", "  on_linux do\n  end", "  rm_r other unless OS.kernel_name",
  '  uses_from_macos "xz"', '  return if RUBY_PLATFORM.include?("linux")',
  "  on_ventura :or_newer do\n  end", "  on_big_sur :or_older do\n  end",
  "    if sys.platform == \"darwin\":"]) {
  test(`a formula with "${code.trim().split("\n")[0]}" keeps its macOS test`, async (t) => {
    assert.equal((await macosSkips(t, {alpha: code})).test, "false")
  })
}

test("dependents are looked for only when a formula in this tap has the changed one as a dependency", async (t) => {
  for (const name of ["alpha", "chenrui333/tap/alpha"]) {
    assert.equal((await macosSkips(t, {alpha: "", beta: `  depends_on "${name}" => :test`})).dependents, "false")
  }
})

test("a manual dispatch skips the same work, and an unknown formula nothing", async (t) => {
  const dispatch = (formulae) => ({eventName: "workflow_dispatch", inputs: {formulae, macos: "true"}})
  assert.deepEqual(await macosSkips(t, {alpha: "", beta: ""}, dispatch("chenrui333/tap/alpha,chenrui333/tap/beta")),
    {test: "true", dependents: "true"})
  assert.equal((await macosSkips(t, {alpha: ""}, dispatch("chenrui333/tap/alpha, chenrui333/tap/missing"))).test, "false")
})

test("the macOS test is skipped only after every Linux build passed and tested every formula", () => {
  const expression = jobText("build-formula-macos").match(/SKIP_BREW_TEST: \$\{\{ (.*) \}\}/)[1]
    .replace(/needs\.[\w-]+\.(?:outputs\.)?([\w-]+)/g, 'need("$1")')
  const skips = (outputs) => new Function("need", `return ${expression}`)((key) => outputs[key] ?? "")
  assert.equal(skips({"macos-skip-test": "true", result: "success"}), true)
  assert.equal(skips({"macos-skip-test": "true", result: "success", untested: "true"}), false)
  assert.equal(skips({"macos-skip-test": "true", result: "failure"}), false)
  assert.equal(skips({"macos-skip-test": "false", result: "success"}), false)
})

test("a Linux build that skipped a formula or ignored its failure reports it as untested", () => {
  const expression = jobText("build-formula").match(/untested: \$\{\{ (.*) \}\}/)[1]
    .replace(/steps\.[\w-]+\.(?:outputs\.)?([\w-]+)/g, 'step("$1")')
  const untested = (values) => new Function("step", `return ${expression}`)((key) => values[key] ?? "")
  assert.equal(untested({outcome: "success"}), "")
  assert.equal(untested({outcome: "success", skipped_or_failed_formulae: "chenrui333/tap/hello"}), "true")
  assert.equal(untested({outcome: "failure"}), "true")
})

test("the test-bot wrapper is where tests.yml runs it and cask CI accepts Ruby files", () => {
  const wrapper = jobText("build-formula").match(/\$GITHUB_WORKSPACE\/(\S+\.rb)"/)[1]
  assert.ok(existsSync(join(__dirname, "../..", wrapper)))
  // `brew generate-cask-ci-matrix` fails on a changed Ruby file anywhere else outside Casks and Formula.
  assert.match(wrapper, /^\.github\/actions\//)
})

test("the macOS wrapper reports omitted tests and propagates linkage failures", (t) => {
  const cwd = mkdtempSync(join(tmpdir(), "test-bot-"))
  t.after(() => rmSync(cwd, {recursive: true, force: true}))
  // Supply only the test-bot interfaces the wrapper calls, without invoking brew.
  mkdirSync(join(cwd, "dev-cmd"))
  mkdirSync(join(cwd, "test_bot"))
  writeFileSync(join(cwd, "dev-cmd/test-bot.rb"), `
    module Homebrew
      def self.failed? = ARGV.include?("--fail-linkage")
      module Cmd
        class TestBotCmd < Struct.new(:args)
          def run
            formulae = Homebrew::TestBot::Formulae.new
            formulae.test("brew", "test", "--verbose", named_args: ["alpha"])
            formulae.test("brew", "linkage", "--test", named_args: ["alpha"])
          end
        end
      end
    end
  `)
  writeFileSync(join(cwd, "test_bot/formulae.rb"), `
    module Homebrew::TestBot
      class Formulae
        def test(*args, named_args:)
          puts "RUN: #{[*args, *named_args].join(" ")}"
        end
      end
    end
  `)
  const wrapper = join(__dirname, "../actions/test-bot-without-test/test-bot.rb")
  for (const fail of [false, true]) {
    writeFileSync(join(cwd, "steps_output.txt"), "Build complete\n")
    const result = spawnSync("ruby", ["-I.", wrapper, ...(fail ? ["--fail-linkage"] : [])], {cwd, encoding: "utf8"})
    assert.equal(result.status, fail ? 1 : 0, result.stderr)
    assert.match(result.stdout, /^RUN: brew linkage --test alpha$/m)
    assert.doesNotMatch(result.stdout, /^RUN: brew test/m)
    assert.match(result.stdout, /^==> NOT RUN: brew test --verbose alpha$/m)
    assert.match(readFileSync(join(cwd, "steps_output.txt"), "utf8"), /^Build complete\s+NOT RUN here, passed on Linux: brew test --verbose alpha/)
  }
})

const portable = "Formula/w/watchfiles.rb"
const passing = {result: "success", passed: "true"}

test("macOS builds follow a passing Linux build and are required for a green conclusion", async () => {
  assert.deepEqual(await formulaCi(portable, passing, "success"), {built: true, ranMacos: true, green: true, labeled: true})
  for (const macos of ["failure", "cancelled"]) {
    assert.deepEqual(await formulaCi(portable, passing, macos), {built: true, ranMacos: true, green: false, labeled: false})
  }
})

test("macOS builds still run when only one Linux build passed, without hiding the failure", async () => {
  assert.deepEqual(await formulaCi(portable, {result: "failure", passed: "true"}, "success"),
    {built: true, ranMacos: true, green: false, labeled: false})
})

test("no macOS runner is requested when no Linux build passed, and CI stays red", async () => {
  // A Linux job that never acquired a runner is cancelled; its rerun decides about macOS again.
  for (const result of ["failure", "cancelled"]) {
    assert.deepEqual(await formulaCi(portable, {result, passed: ""}), {built: true, ranMacos: false, green: false, labeled: false})
  }
})

test("a deferred macOS build that was skipped is never green", () => {
  const needs = {
    "tap-syntax": {result: "success"}, "build-formula": passing, "build-formula-macos": {result: "skipped"},
    "set-environment": {result: "success", "syntax-only": "false", "macos-matrix": '[{"runner":"macos-26"}]'},
  }
  assert.equal(conclude(needs), false)
  assert.equal(jobRuns("label-pr", needs), false)
  delete needs["set-environment"]["macos-matrix"]
  assert.equal(conclude(needs), false)
  assert.equal(jobRuns("label-pr", needs), false)
})

test("platform-only pull requests are green and labeled without a second build job", async () => {
  for (const formulaFile of ["Formula/c/ctxmv.rb", "Formula/a/amdtop.rb"]) {
    assert.deepEqual(await formulaCi(formulaFile, passing), {built: true, ranMacos: false, green: true, labeled: true})
  }
})

test("a syntax-only pull request builds nothing, passes and is not labeled", async () => {
  assert.deepEqual(await formulaCi(portable, null, null, {labels: ["CI-syntax-only"]}),
    {built: false, ranMacos: false, green: true, labeled: false})
})

test("a cancelled run does not go on to request macOS runners", () => {
  const needs = {"build-formula": passing, "set-environment": {result: "success", "macos-matrix": '[{"runner":"macos-26"}]'}}
  assert.equal(jobRuns("build-formula-macos", needs), true)
  assert.equal(jobRuns("build-formula-macos", needs, {cancelled: true}), false)
})

test("deferred macOS builds keep the name and steps of the other formula builds", () => {
  const macos = jobText("build-formula-macos")
  // publish.yml looks for "build-formula (" and rerun reports name the runner.
  assert.match(macos, /^    name: build-formula \(\$\{\{ matrix\.runner \}\}, \$\{\{ matrix\.cleanup \}\}\)$/m)
  assert.match(macos, /^    steps: \*build-steps$/m)
})

test("the skip-livecheck label works in the spelling cask CI needs", async () => {
  for (const [labels, skips] of [[["ci-skip-livecheck"], true], [["CI-skip-livecheck"], true], [["ci-skip-livecheck-min-os"], false]]) {
    const {outputs} = await runEnvironment({formulaFile: "Formula/w/watchfiles.rb", labels})
    assert.equal(/(^| )--skip-livecheck( |$)/.test(outputs.get("test-bot-formulae-args")), skips, labels[0])
  }
})

test("CI-version-downgrade skips only the stable version audit", async () => {
  const {outputs: labeled} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    labels: ["CI-version-downgrade"],
  })
  const {outputs: unlabeled} = await runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
  })

  assert.match(labeled.get("test-bot-formulae-args"), /(^| )--skip-stable-version-audit( |$)/)
  assert.doesNotMatch(unlabeled.get("test-bot-formulae-args"), /--skip-stable-version-audit/)
})

test("merge_group keeps CI-version-downgrade from any PR queued ahead in the group", async () => {
  const groupCommits = [
    {commit: {message: "watchfiles 1.3.0"}, parents: [{}]},
    {commit: {message: "Merge pull request #11 from chenrui333/bump-watchfiles\n\nwatchfiles 1.3.0"}, parents: [{}, {}]},
    {commit: {message: "Merge pull request #12 from chenrui333/bump-other"}, parents: [{}, {}]},
  ]
  const run = (queuedLabels) => runEnvironment({
    formulaFile: "Formula/w/watchfiles.rb",
    eventName: "merge_group",
    mergeGroup: queuedMergeGroup,
    groupCommits,
    queuedLabels,
  })

  const {outputs: downgraded} = await run({11: ["CI-version-downgrade"], 12: []})
  const {outputs: ordinary} = await run({11: ["CI-no-fail-fast"], 12: []})

  assert.match(downgraded.get("test-bot-formulae-args"), /(^| )--skip-stable-version-audit( |$)/)
  assert.doesNotMatch(ordinary.get("test-bot-formulae-args"), /--skip-stable-version-audit/)
})

// #16732 was labeled CI-syntax-only one second after it was opened, and still built on Linux and macOS.
test("a label added after the pull request event was recorded still applies", async () => {
  const run = (labels, eventLabels) => runEnvironment({formulaFile: "Formula/w/watchfiles.rb", labels, eventLabels})
    .then(({outputs}) => outputs.get("syntax-only"))

  assert.equal(await run(["CI-syntax-only"], []), "true")
  assert.equal(await run([], ["CI-syntax-only"]), "false")
})
