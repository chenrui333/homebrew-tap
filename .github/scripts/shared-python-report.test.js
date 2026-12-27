const assert = require("node:assert/strict")
const { execFileSync, spawnSync } = require("node:child_process")
const { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { dirname, join } = require("node:path")
const { pathToFileURL } = require("node:url")
const test = require("node:test")

const tool = join(__dirname, "shared-python-report.py")

// core: { name: { pythons, files, aliases, version } }; `files` are the paths in the bottle, below name/version/.
function run(t, formulae, core) {
  const root = mkdtempSync(join(tmpdir(), "shared-python-"))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  for (const [name, text] of Object.entries(formulae)) {
    const file = join(root, "tap/Formula", name[0], `${name}.rb`)
    mkdirSync(dirname(file), { recursive: true })
    writeFileSync(file, text)
  }
  const entries = Object.entries(core).map(([name, { pythons = [], files, aliases = [], version = "1.0" }]) => {
    let bottle = {}
    if (files) {
      for (const file of files) {
        mkdirSync(dirname(join(root, name, version, file)), { recursive: true })
        writeFileSync(join(root, name, version, file), "")
      }
      execFileSync("tar", ["czf", join(root, `${name}.tar.gz`), "-C", root, name])
      bottle = { stable: { files: { all: { url: pathToFileURL(join(root, `${name}.tar.gz`)).href } } } }
    }
    const build_dependencies = pythons.map(python => `python@${python}`)
    return { name, aliases, versions: { stable: version }, dependencies: [], build_dependencies, bottle }
  })
  writeFileSync(join(root, "core.json"), JSON.stringify(entries))
  const { status, stdout, stderr } = spawnSync(tool, ["--core", join(root, "core.json"), join(root, "tap")], { encoding: "utf8" })
  assert.equal(stderr, "")
  const [now, next = ""] = stdout.split("The next build of these")
  const rows = text => text.split("\n").filter(line => /^\| (?!formula|---)/.test(line))
  return { status, stdout, now: rows(now), next: rows(next) }
}

const packages = (name, ...pythons) => pythons.map(python => `lib/python${python}/site-packages/${name}/__init__.py`)

test("reports a package that core stopped building for the formula's Python", (t) => {
  const { status, now } = run(t, {
    demo: `  depends_on "pydantic" => :no_linkage\n  depends_on "python@3.13"\n`,
    fine: `  depends_on "pydantic" => :no_linkage\n  depends_on "python@3.14"\n`,
  }, { pydantic: { pythons: ["3.14", "3.15"], files: packages("pydantic", "3.14", "3.15") } })
  assert.deepEqual(now, ["| demo | 3.13 | pydantic | 3.14, 3.15 |"])
  assert.equal(status, 3)
})

test("trusts the bottle instead of the Pythons that core lists", (t) => {
  const { status, now, next } = run(t, {
    demo: `  depends_on "certifi" => :no_linkage\n  depends_on "libomp"\n  depends_on "python@3.13"\n`,
  }, {
    certifi: { pythons: ["3.15"], files: packages("certifi", "3.12", "3.13", "3.14", "3.15") },
    libomp: { pythons: ["3.15"], files: ["lib/libomp.dylib"] },
  })
  assert.deepEqual([now, next, status], [[], [], 0])
})

test("separates build tools, which only affect the next build", (t) => {
  const cython = { pythons: ["3.15"], files: ["libexec/lib/python3.15/site-packages/Cython/__init__.py"] }
  const { status, now, next } = run(t, {
    demo: `  depends_on "cython" => :build # for jq
  depends_on "python@3.14"
    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages("python3.14")\n`,
  }, { cython })
  assert.deepEqual([now, next, status], [[], ["| demo | 3.14 | cython | 3.15 |"], 0])
})

test("ignores the private packages of a program that the formula only runs", (t) => {
  const { status } = run(t, { demo: `  depends_on "conan"\n  depends_on "python@3.14"\n` },
    { conan: { pythons: ["3.15"], files: ["libexec/lib/python3.15/site-packages/conan/__init__.py"] } })
  assert.equal(status, 0)
})

test("ignores a second Python that only helps with the build", (t) => {
  const { status } = run(t, {
    demo: `  depends_on "python@3.13" => :build # for flit 2\n  depends_on "cffi" => :no_linkage\n  depends_on "python@3.14"\n`,
  }, { cffi: { pythons: ["3.14", "3.15"], files: packages("cffi", "3.14", "3.15") } })
  assert.equal(status, 0)
})

test("follows aliases of core formulae", (t) => {
  const { now } = run(t, { demo: `  depends_on "pillow@13" => :no_linkage\n  depends_on "python@3.13"\n` },
    { pillow: { aliases: ["pillow@13"], pythons: ["3.15"], files: packages("PIL", "3.15") } })
  assert.deepEqual(now, ["| demo | 3.13 | pillow@13 | 3.15 |"])
})

test("compares formulae of this tap that share packages", (t) => {
  const { now } = run(t, {
    graph: `  depends_on "watcher" => :no_linkage\n  depends_on "python@3.14"\n    formula_opt_libexec("watcher")\n`,
    watcher: `  depends_on "python@3.15"\n`,
  }, { pydantic: {} })
  assert.deepEqual(now, ["| graph | 3.14 | watcher | 3.15 |"])
})

test("reports an extension that was built against an older core library", (t) => {
  const formula = version => `  depends_on "pytorch"
  depends_on "python@3.14"

  resource "torch" do
    url "https://github.com/pytorch/pytorch/releases/download/v${version}/pytorch-v${version}.tar.gz"
    sha256 "0"
  end
    odie "The torch source must match" if
      resource("torch").version != Formula["pytorch"].version\n`
  const { status, now } = run(t, { old: formula("2.15.0"), current: formula("2.16.0") }, { pytorch: { version: "2.16.0" } })
  assert.deepEqual(now, ["| old | torch 2.15.0 | pytorch | 2.16.0 |"])
  assert.equal(status, 3)
})

// Runs the workflow's own step, with the script replaced by a call that reads the given core list.
function step(t, event, core, formula = `  depends_on "pytorch"\n  depends_on "python@3.14"\n`) {
  const root = mkdtempSync(join(tmpdir(), "shared-python-"))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  mkdirSync(join(root, ".github/scripts"), { recursive: true })
  mkdirSync(join(root, "Formula"))
  if (formula) writeFileSync(join(root, "Formula/demo.rb"), formula)
  writeFileSync(join(root, "core.json"), JSON.stringify(core))
  writeFileSync(join(root, ".github/scripts/shared-python-report.py"),
    `#!/usr/bin/env bash\nexec "${tool}" --core core.json .\n`, { mode: 0o755 })
  const workflow = readFileSync(join(__dirname, "../workflows/shared-python-report.yml"), "utf8")
  const script = workflow.split("        run: |\n")[1].replace(/^ {10}/gm, "")
  const { status, stdout, stderr } = spawnSync("bash", ["-e", "-o", "pipefail", "-c", script], {
    cwd: root,
    encoding: "utf8",
    env: { ...process.env, GITHUB_EVENT_NAME: event, GITHUB_STEP_SUMMARY: join(root, "summary.md") },
  })
  return { status, stdout, stderr }
}

test("the workflow fails on a crash, also for a pull request", (t) => {
  for (const event of ["pull_request", "schedule"]) {
    const { status, stderr } = step(t, event, [{ aliases: [] }])
    assert.match(stderr, /KeyError/)
    assert.equal(status, 1)
  }
})

test("the workflow fails when there is nothing to compare", (t) => {
  const pytorch = { name: "pytorch", versions: { stable: "2.16.0" }, bottle: {} }
  for (const [core, formula] of [[[], undefined], [[pytorch], ""]]) {
    const { status, stdout } = step(t, "pull_request", core, formula)
    assert.match(stdout, /no formulae to compare/)
    assert.equal(status, 75)
  }
})

test("affected formulae fail the scheduled run, but not a pull request", (t) => {
  const formula = `  depends_on "python@3.14"
  resource "torch" do
    version "2.15.0"
  end
    resource("torch").version != Formula["pytorch"].version\n`
  const core = [{ name: "pytorch", versions: { stable: "2.16.0" }, bottle: {} }]
  assert.equal(step(t, "pull_request", core, formula).status, 0)
  assert.equal(step(t, "schedule", core, formula).status, 3)
})
