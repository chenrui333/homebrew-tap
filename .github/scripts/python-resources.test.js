const assert = require("node:assert/strict")
const { execFileSync, spawnSync } = require("node:child_process")
const { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

const tool = join(__dirname, "python-resources.py")
// Recorded from PyPI and the sdists on 2026-12-27, for the releases that these tests name.
const recorded = join(__dirname, "python-resources.metadata.json")
const { facts, releases, ...rest } = JSON.parse(readFileSync(recorded, "utf8"))

// Invented releases for conflicts that no real packages have at the moment: { "name@1.0": { requires, dist } }.
function invent(packages) {
  const data = structuredClone({ facts, releases, ...rest })
  for (const [id, { requires = [], dist = [], backend = "flit_core.buildapi", plugin = false }] of Object.entries(packages)) {
    const [name, version] = id.split("@")
    const url = `https://files.pythonhosted.org/packages/${name}-${version}.tar.gz`
    data.releases[name] = { ...data.releases[name], [version]: { url, sha256: "0", python: "", uploaded: "2026-01-01T00:00:00Z" } }
    data.facts[url] = { requires, dist, backend, own_backend: false, imports: [], empty: false, hatch_plugin: plugin }
    data.dist[`${name}==${version}`] = dist
  }
  return data
}

function resource(id, label = id.split("@")[0], extra = "", data = { releases }) {
  const [name, version] = id.split("@")
  const { url, sha256 } = data.releases[name][version]
  return `  resource "${label}" do\n    url "${url}"\n    sha256 "${sha256}"\n${extra}  end\n`
}

const cheznav = version => Object.keys(facts).find(url => url.endsWith(`/cheznav-${version}.tar.gz`))

const needsNothing = releases["flit-core"]["4.2.0"].url

// The shape most formulae share: build tools first, then the other resources, then the main source.
function formula({ url = needsNothing, python = "3.14", pypi = "", resources, build, prepare = "", rest }) {
  return `class Example < Formula
  include Language::Python::Virtualenv

  url "${url}"
  sha256 "0"

  depends_on "python@${python}"

${pypi && `  pypi_packages ${pypi}\n\n`}${resources.map(id => id.includes("resource \"") ? id : resource(id)).join("\n")}
  deny_network_access!

  def install
${prepare}    venv = virtualenv_create(libexec, "python${python}")
    build_resources = %w[${build}]
    build_resources.each do |name|
      venv.pip_install resource(name), build_isolation: false
    end
${rest ?? `    venv.pip_install resources.reject { |r| build_resources.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false`}
  end
end
`
}

function run(t, command, text, base, data) {
  const directory = mkdtempSync(join(tmpdir(), "python-resources-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const [file, old, metadata] = ["new.rb", "old.rb", "metadata.json"].map(name => join(directory, name))
  if (data) writeFileSync(metadata, JSON.stringify(data))
  writeFileSync(file, text)
  if (base !== undefined) writeFileSync(old, base)
  const result = spawnSync("python3", [tool, command, file, "--metadata", data ? metadata : recorded, ...(base === undefined ? [] : ["--base", old])],
    { encoding: "utf8", timeout: 20000 })
  assert.equal(result.error, undefined)
  assert.equal(result.stderr, "")
  return { status: result.status, output: result.stdout, text: readFileSync(file, "utf8") }
}

const buildList = text => text.match(/build_resources = %w\[(.*?)\]/s)[1].trim().split(/\s+/)
const extraPackages = text => text.match(/extra_packages: +%w\[(.*?)\n? *\]/s)[1].trim().split(/\s+/)
const labels = text => [...text.matchAll(/^ {2}resource "(.+)" do$/gm)].map(match => match[1])

// Every tool that builds itself or others with setuptools or hatchling, in a valid order.
const tools = ["setuptools@84.2.1", "flit-core@3.12.0", "poetry-core@2.5.0", "packaging@26.4", "pathspec@1.1.1",
  "calver@2025.10.20", "trove-classifiers@2026.9.21.13", "vcs-versioning@2.6.0", "setuptools-scm@10.3.4",
  "pluggy@1.7.0", "tomlkit@0.15.3", "hatchling@1.33.0", "hatch-vcs@0.5.0"]
const names = ids => ids.map(id => id.split("@")[0])
const byName = ids => ids.toSorted((a, b) => a.split("@")[0] < b.split("@")[0] ? -1 : 1)
const listed = ids => `extra_packages: %w[${names(ids).toSorted().join(" ")}]`
const only = 'package_name: "", '

test("cheznav 0.4.0: a formula without pypi_packages gets its dropped tools back and new ones for platformdirs 4.16", t => {
  const runtime = ["linkify-it-py", "markdown-it-py", "mdit-py-plugins", "mdurl", "pygments", "rich", "textual",
    "typing-extensions", "uc-micro-py"].map(name => `${name}@${Object.keys(releases[name])[0]}`)
  const prepare = `    inreplace buildpath/"pyproject.toml", 'requires = ["uv_build>=0.10.11,<0.12.0"]', 'requires = ["setuptools"]'\n`
  // The old version vendored wheels, which need no tools themselves.
  const dropped = tools.filter(id => !/calver|poetry-core/.test(id)).map(id => resource(id).replace(".tar.gz", "-py3-none-any.whl"))
  const shape = { build: "setuptools", prepare }
  const old = formula({ ...shape, url: cheznav("0.3.0"), resources: [...byName([...runtime, "platformdirs@4.13.5"]), ...dropped] })
  const bumped = formula({ ...shape, url: cheznav("0.4.0"), resources: byName([...runtime, "platformdirs@4.16.0"]) })
  const { status, output, text } = run(t, "repair", bumped, old)
  assert.equal(status, 0, output)

  const wanted = [...names(tools), "hatch-fancy-pypi-readme", "python-sbom-backend"].toSorted()
  assert.deepEqual(labels(text), [...names(runtime), "platformdirs", ...wanted].toSorted())
  assert.deepEqual(extraPackages(text), wanted.map(name => name === "flit-core" ? "flit-core==3.12.0" : name))
  assert.match(text, /^ {2}# mdurl and typing-extensions reject newer releases of flit-core\.\n {2}pypi_packages/m)
  assert.match(text, / {2}def install\n {4}# platformdirs .*\n {4}ENV\["PYTHON_SBOM_DISABLE"\] = "1"\n/)
  const order = buildList(text)
  for (const [first, second] of [["flit-core", "packaging"], ["poetry-core", "tomlkit"], ["calver", "trove-classifiers"],
    ["setuptools-scm", "pluggy"], ["pluggy", "hatchling"], ["tomlkit", "hatchling"], ["hatchling", "hatch-vcs"]]) {
    assert.ok(order.includes(first) && order.indexOf(first) < order.indexOf(second), `${first} before ${second}: ${order}`)
  }
  assert.equal(run(t, "check", text, "").status, 0)
  assert.equal(run(t, "repair", text, old).text, text)
  // The same bump without a repair is what cost builds.
  assert.match(run(t, "check", bumped, old).output, /^error: platformdirs 4\.16\.0 needs python-sbom-backend>=0\.1 to build/m)
})

test("a tool that only a newer sdist needs is added in a valid place, and nothing else changes", t => {
  const shape = { pypi: only + listed(tools), build: names(tools).join(" ") }
  const old = formula({ ...shape, resources: byName([...tools, "platformdirs@4.13.5"]) })
  const bumped = formula({ ...shape, resources: byName([...tools, "platformdirs@4.16.0"]) })
  const { status, output, text } = run(t, "repair", bumped, old)
  assert.equal(status, 0, output)
  assert.deepEqual(buildList(text), [...names(tools), "hatch-fancy-pypi-readme", "python-sbom-backend"])
  assert.deepEqual(labels(text), [...labels(bumped), "hatch-fancy-pypi-readme", "python-sbom-backend"].toSorted())
  assert.match(text, /PYTHON_SBOM_DISABLE/)
  assert.equal(run(t, "check", text, "").status, 0)
})

test("a newer tool than packages accept is pinned when one release satisfies all of them", t => {
  const shape = { pypi: `${only}extra_packages: %w[click flit-core]`, build: "flit-core" }
  const old = formula({ ...shape, resources: ["click@8.5.1", "flit-core@3.12.0"] })
  const bumped = formula({ ...shape, resources: ["click@8.5.1", "flit-core@4.2.0"] })
  const { status, text } = run(t, "repair", bumped, old)
  assert.equal(status, 0)
  assert.match(text, /flit_core-3\.12\.0\.tar\.gz/)
  assert.deepEqual(extraPackages(text), ["click", "flit-core==3.12.0"])
  // pip does not enforce the bound, and such formulae build, so CI does not fail for it.
  const checked = run(t, "check", bumped, old)
  assert.equal(checked.status, 0)
  assert.match(checked.output, /^warning: click 8\.5\.1 needs flit_core<4,>=3\.11 to build, but the resource is flit-core 4\.2\.0$/m)
})

test("a tool that is too old is replaced and its pin removed, also when another package has an upper bound", t => {
  const shape = { pypi: `${only}extra_packages: %w[click flit-core==3.12.0 more-itertools]`, build: "flit-core" }
  const old = formula({ ...shape, resources: ["click@8.5.1", "flit-core@3.12.0"] })
  const bumped = formula({ ...shape, resources: ["click@8.5.1", "flit-core@3.12.0", "more-itertools@11.2.1"] })
  assert.match(run(t, "check", bumped, old).output, /^error: more-itertools 11\.2\.1 needs flit_core<5,>=4 to build/m)
  const { status, text } = run(t, "repair", bumped, old)
  assert.equal(status, 0)
  assert.match(text, /flit_core-4\.2\.0\.tar\.gz/)
  assert.deepEqual(extraPackages(text), ["click", "flit-core", "more-itertools"])
})

test("a second version of a tool that the bump dropped comes back unchanged", t => {
  const second = resource("flit-core@4.2.0", "build-flit-core-4.2.0")
  const shape = {
    pypi: `${only}extra_packages: %w[click flit-core==3.12.0 more-itertools]`, build: "flit-core",
    rest: `    venv.pip_install resource("click"), build_isolation: false
    venv.pip_install resource("build-flit-core-4.2.0"), build_isolation: false
    venv.pip_install resource("more-itertools"), build_isolation: false`,
  }
  const old = formula({ ...shape, resources: [second, "click@8.5.1", "flit-core@3.12.0", "more-itertools@11.2.1"] })
  const bumped = formula({ ...shape, resources: ["click@8.5.1", "flit-core@3.12.0", "more-itertools@11.2.1"] })
  const { status, output, text } = run(t, "repair", bumped, old)
  assert.equal(status, 0, output)
  assert.equal(text, old)
})

test("a dropped tool that nothing needs any more leaves the build list", t => {
  const shape = { pypi: `${only}extra_packages: %w[click]`, build: "flit-core poetry-core" }
  const old = formula({ ...shape, resources: ["click@8.5.1", "flit-core@3.12.0", "poetry-core@2.5.0", "tomlkit@0.15.3"] })
  const { status, text } = run(t, "repair", formula({ ...shape, resources: ["click@8.5.1"] }), old)
  assert.equal(status, 0)
  assert.deepEqual(buildList(text), ["flit-core"])
  assert.deepEqual(labels(text), ["click", "flit-core"])
})

const refused = [
  ["a new tool that compiles code", { resources: ["caio@1.0.1"], build: "flit-core" },
    /^caio needs maturin<2,>=1\.12: maturin takes more than a resource, add it by hand$/m],
  ["a new uv_build package", { resources: ["textual-image@0.14.4"], build: "flit-core" }, /^textual-image needs uv_build~=0\.11: uv-build takes/m],
  ["install code for a resource that the new version does not depend on",
    { resources: [], build: "flit-core", rest: `    resource("click").stage { venv.pip_install Pathname.pwd, build_isolation: false }` },
    /^the new version no longer depends on click, but install handles that resource by name: remove that code$/m],
  ["an install method it cannot follow",
    { resources: ["platformdirs@4.16.0", ...tools], build: names(tools).join(" "), rest: "    resources.each_slice(2) { |pair| venv.pip_install pair, build_isolation: false }" },
    /^install has no plain `build_resources = %w\[\.\.\.\]` list, so these need a place by hand: hatch-fancy-pypi-readme and python-sbom-backend$/m],
  ["a tool with a patch", { resources: ["more-itertools@11.2.1"], build: "flit-core", patched: true },
    /^more-itertools needs flit_core<5,>=4: flit-core 3\.12\.0 has a patch, another source, a second version or a platform block/m],
]
for (const [name, { resources, patched, ...shape }, reason] of refused) {
  test(`repair refuses ${name}, says why and leaves the file alone`, t => {
    const flit = patched ? resource("flit-core@3.12.0", "flit-core", '\n    patch do\n      url "https://example.org/fix.patch"\n    end\n') : "flit-core@3.12.0"
    const text = formula({ ...shape, pypi: `${only}extra_packages: %w[flit-core]`, resources: [flit, ...resources.filter(id => !id.startsWith("flit-core"))] })
    const base = formula({ ...shape, pypi: `${only}extra_packages: %w[flit-core]`,
      resources: ["click@8.5.1", flit, ...tools.filter(id => resources.includes(id) && !id.startsWith("flit-core"))] })
    const result = run(t, "repair", text, base)
    assert.equal(result.status, 1)
    assert.match(result.output, reason)
    assert.equal(result.text, text)
  })
}

test("CI fails for new problems and only warns about those that the base has", t => {
  const shape = { pypi: `${only}extra_packages: %w[tomlkit]`, resources: ["poetry-core@2.5.0", "tomlkit@0.15.3"] }
  const wrong = formula({ ...shape, build: "tomlkit poetry-core" })
  const messages = ["poetry-core has to be installed before tomlkit", "poetry-core is only needed to build"]
  const fresh = run(t, "check", wrong, formula({ ...shape, pypi: `${only}extra_packages: %w[poetry-core tomlkit]`, build: "poetry-core tomlkit" }))
  assert.equal(fresh.status, 1)
  for (const message of messages) assert.match(fresh.output, new RegExp(`^error: ${message}`, "m"))
  const inherited = run(t, "check", wrong, wrong)
  assert.equal(inherited.status, 0)
  for (const message of messages) assert.match(inherited.output, new RegExp(`^warning: ${message}`, "m"))
})

test("CI names what makes brew bump fail for every version", t => {
  const text = formula({
    pypi: `${only}extra_packages: %w[click flit-core>=3.12,<4]`, build: "flit-core",
    resources: ["click@8.5.1", "  # A comment between two blocks.\n" + resource("flit-core@3.12.0")],
  })
  const { status, output } = run(t, "check", text, "")
  assert.equal(status, 1)
  assert.match(output, /^error: brew passes the extra_packages entry flit-core>=3\.12,<4 to pip as flit-core>=3-12,<4/m)
  assert.match(output, /^note: `brew bump` stops with an error: resource blocks are not contiguous$/m)
})

test("markers follow the formula's Python, and Homebrew's Python up to 3.14 brings wheel", t => {
  const python = script => execFileSync("python3", ["-B", "-c", `import importlib.util, json, sys
spec = importlib.util.spec_from_file_location("tool", ${JSON.stringify(tool)})
tool = importlib.util.module_from_spec(spec); spec.loader.exec_module(tool)
${script}`], { encoding: "utf8" })
  const requires = version => python(`
f = tool.Formula(${JSON.stringify(formula({ resources: [], build: "" }))}.replace("3.14", "${version}"))
c = tool.Checker(f, tool.Index({}))
print([n for n, _ in c.parse(['tomli; python_version < "3.11"', 'cython; python_version >= "3.14"',
                              'pyobjc-core; sys_platform == "darwin"'], "linux")], "wheel" in f.brewed)`).trim()
  assert.equal(requires("3.13"), "[] True")
  assert.equal(requires("3.15"), "['cython'] False")
})

test("sdists are read without unpacking or running them", t => {
  const directory = mkdtempSync(join(tmpdir(), "python-resources-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const write = (path, text) => {
    mkdirSync(join(directory, path, ".."), { recursive: true })
    writeFileSync(join(directory, path), text)
  }
  // As in soundfile, python-dateutil and awsui's dependencies.
  write("old-1.0/setup.py", `from setuptools import setup
import cffi
open(${JSON.stringify(join(directory, "executed"))}, "w")
NEEDS = ["setuptools_scm<8.0"]
setup(name="old", setup_requires=NEEDS)
`)
  write("old-1.0/setup.cfg", "[options]\nsetup_requires = cffi>=1.0; wheel\n")
  write("old-1.0/PKG-INFO", "Metadata-Version: 2.4\nName: old\nVersion: 1.0\nDynamic: Requires-Dist\n")
  write("new-1.0/pyproject.toml", `[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"
[tool.hatch.build.hooks.custom]
dependencies = ["editables"]
[tool.hatch.build.targets.wheel.hooks.mypyc]
enable-by-default = false
dependencies = ["mypy"]
`)
  write("new-1.0/PKG-INFO", "Metadata-Version: 2.4\nName: new\nVersion: 1.0\n")
  write("new-1.0/tests/pyproject.toml", "this is not TOML")
  const read = name => {
    execFileSync("tar", ["-czf", `${name}.tar.gz`, name], { cwd: directory })
    return JSON.parse(execFileSync("python3", ["-B", "-c", `import importlib.util, json
spec = importlib.util.spec_from_file_location("tool", ${JSON.stringify(tool)})
tool = importlib.util.module_from_spec(spec); spec.loader.exec_module(tool)
print(json.dumps(tool.facts_from(tool.build_files(open("${name}.tar.gz", "rb"), "${name}.tar.gz"))))`], { cwd: directory, encoding: "utf8" }))
  }
  const old = read("old-1.0")
  assert.deepEqual(old.requires, ["setuptools", "cffi>=1.0", "wheel", "setuptools_scm<8.0"])
  assert.deepEqual(old.imports, ["cffi", "setuptools"])
  assert.equal(old.dist, null)
  const recent = read("new-1.0")
  assert.deepEqual(recent.requires, ["hatchling", "editables"])
  assert.deepEqual(recent.dist, [])
  assert.equal(existsSync(join(directory, "executed")), false)
})

// Runs Python code with the tool loaded as `tool`.
function python(t, script) {
  const cwd = mkdtempSync(join(tmpdir(), "python-resources-"))
  t.after(() => rmSync(cwd, { recursive: true, force: true }))
  return JSON.parse(execFileSync("python3", ["-B", "-c", `import importlib.util, io, json, tarfile, zipfile
spec = importlib.util.spec_from_file_location("tool", ${JSON.stringify(tool)})
tool = importlib.util.module_from_spec(spec); spec.loader.exec_module(tool)
def outcome(call):
    try:
        return call()
    except Exception as error:
        return [type(error).__name__, str(error)]
${script}`], { cwd, encoding: "utf8" }))
}

test("Hatch plugins stay required although PKG-INFO states what they compute", t => {
  // hatchling loads every plugin that tool.hatch.metadata.hooks names, so attrs and httpx2 do not build without them.
  const requires = (plugins, hooks) => python(t, `
files = {"pyproject.toml": """[build-system]
requires = ${JSON.stringify(plugins)}
build-backend = "hatchling.build"
[project]
name = "x"
dynamic = ["readme", "version"]
${hooks}
""", "PKG-INFO": "Metadata-Version: 2.4\\nName: x\\nVersion: 1\\n\\nReadme"}
print(json.dumps(tool.facts_from(files)["requires"]))`)
  const attrs = ["hatchling", "hatch-vcs", "hatch-fancy-pypi-readme>=23.2.0"]
  assert.deepEqual(requires(attrs, '[tool.hatch.metadata.hooks.fancy-pypi-readme]\ncontent-type = "text/markdown"'), attrs)
  const httpx2 = ["hatchling", "hatch-fancy-pypi-readme", "uv-dynamic-versioning>=0.14.1"]
  assert.deepEqual(requires(httpx2, "[tool.hatch.metadata.hooks.uv-dynamic-versioning]\n[tool.hatch.metadata.hooks.fancy-pypi-readme]"), httpx2)
})

test("Poetry's version syntax becomes real bounds", t => {
  const converted = python(t, `
values = ["*", "1.2", "^1.2.3", "^0.2.3", "~1.2", "~=1.2", ">=1,<2", "1.*", {"version": "^2", "extras": ["cli"], "markers": "sys_platform == 'linux'"},
          {"version": "*", "platform": "win32"}]  # the last as in Pocker
print(json.dumps([tool.poetry_requirement("a", v) for v in values]))`)
  assert.deepEqual(converted, ["a", "a==1.2", "a>=1.2.3,<2", "a>=0.2.3,<0.3", "a>=1.2,<1.3", "a~=1.2", "a>=1,<2", "a==1.*",
    "a[cli]>=2,<3; (sys_platform == 'linux')", 'a; sys_platform == "win32"'])
})

test("cut off answers and error pages are outages, and a missing file is not", t => {
  const results = python(t, `
import email.message, http.client
tool.time.sleep = lambda seconds: calls.append(seconds)
class Answer(io.BytesIO):
    pass
class Cut(io.BytesIO):
    def read(self, *args): raise http.client.IncompleteRead(b"")
def answers(make):
    global calls
    calls = []
    def urlopen(*args, **kwargs):
        value = make()
        if isinstance(value, Exception): raise value
        return value
    tool.urllib.request.urlopen = urlopen
    return [outcome(lambda: tool.Index().dist("x", "1"))[0], len(calls)]
print(json.dumps([
    answers(lambda: Answer(b"<html>maintenance</html>")),
    answers(lambda: Cut()),
    answers(lambda: http.client.BadStatusLine("")),
    answers(lambda: tool.urllib.error.HTTPError("u", 503, "", email.message.Message(), None)),
    answers(lambda: tool.urllib.error.HTTPError("u", 404, "", email.message.Message(), None)),
]))`)
  assert.deepEqual(results, [["Unreachable", 2], ["Unreachable", 2], ["Unreachable", 2], ["Unreachable", 2], ["Missing", 0]])
})

test("oversized build files are refused before they are read", t => {
  const results = python(t, `
size = tool.MAX_BUILD_FILE + 1
packed = io.BytesIO()
with tarfile.open(fileobj=packed, mode="w:gz") as archive:
    member = tarfile.TarInfo("x-1/PKG-INFO"); member.size = size
    archive.addfile(member, io.BytesIO(bytes(size)))
zipped = io.BytesIO()
with zipfile.ZipFile(zipped, "w", zipfile.ZIP_DEFLATED) as archive:
    archive.writestr("x-1/PKG-INFO", bytes(size))
packed.seek(0); zipped.seek(0)
found = [outcome(lambda: tool.build_files(packed, "x-1.tar.gz")), outcome(lambda: tool.build_files(zipped, "x-1.zip"))]
tool.MAX_ZIP = 10; zipped.seek(0)
found.append(outcome(lambda: tool.build_files(zipped, "x-1.zip")))
def exhausted(files): raise MemoryError
tool.facts_from = exhausted
index = tool.Index(); index.open = lambda *args: {}
found.append(outcome(lambda: index.facts("https://example.org/x-1.tar.gz")))
print(json.dumps(found))`)
  assert.deepEqual(results.map(([type]) => type), Array(4).fill("Unrepairable"))
  assert.match(results[0][1], /build file of 2097153 bytes/)
})

const runtimeCases = {
  "tclint: pathspec==0.11.2 at run time, while a newer hatchling wants 1.0": {
    packages: { "app@1.0": { dist: ["pathspec==0.11.2"] }, "hatchling@2.0": { requires: [], dist: ["pathspec>=1.0"] }, "addon@1.0": { requires: ["hatchling"] } },
    before: ["flit-core@3.12.0", "hatchling@1.33.0", "pathspec@0.11.2"], after: ["addon@1.0", "flit-core@3.12.0", "hatchling@2.0", "pathspec@0.11.2"],
    build: "flit-core pathspec hatchling", refused: /no release of pathspec satisfies every package: .*example needs pathspec==0\.11\.2/,
  },
  "an upper bound of a build does not lower what the program needs": {
    packages: { "app@1.0": { dist: ["packaging>=26"] }, "packaging@25.0": {}, "addon@1.0": { requires: ["packaging<26"] } },
    before: ["packaging@26.4"], after: ["addon@1.0", "packaging@26.4"], build: "packaging",
  },
  "a build does not raise a package above the bound of the program": {
    packages: { "app@1.0": { dist: ["packaging<26"] }, "packaging@25.0": {}, "addon@1.0": { requires: ["packaging>=26"] } },
    before: ["packaging@25.0"], after: ["addon@1.0", "packaging@25.0"], build: "packaging", refused: /no release of packaging satisfies/,
  },
  "a bound that only a requested extra has counts too": {
    packages: { "app@1.0": { dist: ["lib[fast]"] }, "lib@1.0": { dist: ['packaging<26; extra == "fast"'] }, "packaging@25.0": {}, "addon@1.0": { requires: ["packaging>=26"] } },
    before: ["lib@1.0", "packaging@25.0"], after: ["addon@1.0", "lib@1.0", "packaging@25.0"], build: "packaging", refused: /lib needs packaging<26/,
  },
  "an extra of package_name counts too": {
    packages: { "app@1.0": { dist: ['packaging<26; extra == "fast"'] }, "packaging@25.0": {}, "addon@1.0": { requires: ["packaging>=26"] } }, packageName: "app[fast]",
    before: ["packaging@25.0"], after: ["addon@1.0", "packaging@25.0"], build: "packaging", refused: /no release of packaging satisfies/,
  },
}
for (const [name, { packages, before, after, build, refused, packageName }] of Object.entries(runtimeCases)) {
  test(`runtime requirements are strict: ${name}`, t => {
    const data = invent(packages)
    const text = ids => formula({
      url: data.releases.app["1.0"].url, build, resources: ids.map(id => resource(id, undefined, "", data)),
      pypi: `${packageName ? `package_name: "${packageName}", ` : ""}extra_packages: %w[addon flit-core hatchling]`,
    })
    const result = run(t, "repair", text(after), text(before), data)
    assert.equal(result.status, refused ? 1 : 0, result.output)
    if (refused) assert.match(result.output, new RegExp(refused.source.replace("example needs", "app needs")))
    assert.equal(result.text, text(after))
  })
}

test("socksio: flit-core 4 rejects [tool.flit.metadata], so there the bound is an error and decides", t => {
  const old = python(t, `
files = {"pyproject.toml": """[build-system]
requires = ["flit_core >=2,<3"]
build-backend = "flit_core.buildapi"
[tool.flit.metadata]
module = "socksio"
"""}
print(json.dumps(tool.facts_from(files)))`)
  assert.equal(old.old_flit, true)
  const data = invent({ "socksio@1.0.0": { requires: old.requires } })
  Object.values(data.facts).find(fact => fact.requires === old.requires).old_flit = true
  const text = (...ids) => formula({ pypi: `${only}extra_packages: %w[flit-core more-itertools socksio]`, build: "flit-core",
    resources: ids.map(id => resource(id, undefined, "", data)) })
  const checked = run(t, "check", text("flit-core@4.2.0", "socksio@1.0.0"), "", data)
  assert.equal(checked.status, 1)
  assert.match(checked.output, /^error: socksio 1\.0\.0 needs flit_core<3,>=2 to build, but the resource is flit-core 4\.2\.0$/m)
  // Flit 3 is above its bound as well, but builds it.
  assert.equal(run(t, "check", text("flit-core@3.12.0", "socksio@1.0.0"), "", data).status, 0)
  const repaired = run(t, "repair", text("flit-core@4.2.0", "socksio@1.0.0"), text("flit-core@4.2.0"), data)
  assert.equal(repaired.status, 0, repaired.output)
  assert.match(repaired.text, /flit_core-3\.12\.0\.tar\.gz/)
  const conflict = run(t, "repair", text("flit-core@4.2.0", "more-itertools@11.2.1", "socksio@1.0.0"), text("flit-core@4.2.0"), data)
  assert.equal(conflict.status, 1)
  assert.match(conflict.output, /no release of flit-core satisfies every package/)
})

test("another source stops brew only for packages that it does not resolve", t => {
  const source = name => `  resource "${name}" do\n    url "https://github.com/o/${name}.git"\n  end\n`
  const { output } = run(t, "check", formula({ pypi: `${only}extra_packages: %w[click flit-core]`, build: "flit-core",
    resources: [source("click"), "flit-core@3.12.0", source("other")] }), "")
  assert.match(output, /^note: `brew bump` stops with an error: non-PyPI resources: other$/m)
  assert.match(output, /^note: `brew bump` replaces the source of click by the archive on PyPI at the next release$/m)
})

test("tools that exclude each other end in a refusal instead of a loop", t => {
  const data = invent({
    "alpha@1.0": { dist: ["beta>=2"] }, "alpha@2.0": { dist: ["beta<2"] },
    "beta@1.0": { dist: ["alpha<2"] }, "beta@2.0": { dist: ["alpha>=2"] },
    "addon@1.0": { requires: ["alpha", "beta"] },
  })
  const text = ids => formula({ pypi: `${only}extra_packages: %w[addon alpha beta]`, build: "alpha beta",
    resources: ids.map(id => resource(id, undefined, "", data)) })
  const bumped = text(["addon@1.0", "alpha@1.0", "beta@1.0"])
  const { status, output, text: after } = run(t, "repair", bumped, text(["alpha@1.0", "beta@1.0"]), data)
  assert.equal(status, 1)
  assert.match(output, /alpha|beta/)
  assert.equal(after, bumped)
})

test("every requirement line of a package counts", t => {
  const data = invent({ "addon@1.0": { requires: ["packaging>=26", "packaging!=26.4"] }, "packaging@25.0": {}, "packaging@26.0": {} })
  const text = (...ids) => formula({ pypi: `${only}extra_packages: %w[addon packaging]`, build: "packaging",
    resources: ids.map(id => resource(id, undefined, "", data)) })
  const { status, output, text: after } = run(t, "repair", text("addon@1.0", "packaging@25.0"), text("packaging@25.0"), data)
  assert.equal(status, 0, output)
  assert.match(after, /packaging-26\.0\.tar\.gz/)
})

test("a core formula counts for the Pythons that it lists or that its bottle has packages for", t => {
  const results = python(t, `
def bottle(*paths):
    packed = io.BytesIO()
    with tarfile.open(fileobj=packed, mode="w:gz") as archive:
        for path in paths: archive.addfile(tarfile.TarInfo(path))
    packed.seek(0); return packed
bottles = {
    "cython": bottle("cython/3.3.2/libexec/lib/python3.15/site-packages/Cython/__init__.py"),
    "python-setuptools": bottle(*(f"python-setuptools/84/lib/python3.{n}/site-packages/setuptools/__init__.py" for n in (12, 13, 14, 15))),
    "patchelf": bottle("patchelf/1.0/bin/patchelf"),
}
opened = []
def answer(url, read, accept=""):
    opened.append(url.rpartition("/")[2])
    if url.startswith("https://ghcr.io/"): return read(bottles[opened[-1]])
    name = opened[-1].removesuffix(".json")
    if name not in bottles: raise tool.Missing(url)
    return {"dependencies": [], "build_dependencies": ["python@3.15"],
            "bottle": {"stable": {"files": {"x86_64_linux": {"url": f"https://ghcr.io/v2/{name}"}}}}}
index = tool.Index(); index.open = answer
print(json.dumps([[index.shares(*q) for q in (("cython", "3.15"), ("cython", "3.14"), ("cython", "3.13"), ("python-setuptools", "3.13"),
                                              ("patchelf", "3.13"), ("elsewhere", "3.13"))], opened]))`)
  assert.deepEqual(results[0], [true, false, false, true, true, true])
  // Each answer is read once, and a bottle only when the list does not have the Python.
  assert.deepEqual(results[1], ["cython.json", "cython", "python-setuptools.json", "python-setuptools", "patchelf.json", "patchelf", "elsewhere.json"])
})

// autotools-language-server and mvt: jq and PyYAML import Cython, which core only has for its newest Python.
const cythonPath = `    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages(python3)\n\n`
function withCython({ id = "jq@1.13.0", python: version = "3.14", backend, prepare = "", build = "setuptools" } = {}) {
  const data = invent({ [id]: { requires: ["cython==3.2.3"], backend }, "cython@3.2.3": { requires: ["setuptools"] } })
  data.core = { cython: { pythons: ["3.15"], bottle: "cython" } }
  data.bottles = { cython: ["3.15"] }
  const text = formula({ python: version, pypi: `${only}extra_packages: %w[${id.split("@")[0]} setuptools]`, build, prepare: prepare + cythonPath,
    resources: [resource(id, undefined, "", data), "setuptools@84.2.1"] })
    .replace(`  depends_on "python@`, `  depends_on "cython" => :build # for jq\n  depends_on "ninja" => :build\n  depends_on "python@`)
  return { data, text }
}

test("a build tool of a core formula that lacks the formula's Python becomes a resource", t => {
  const { data, text } = withCython()
  const message = "jq 1.13.0 needs cython==3.2.3 to build, and the cython formula does not have it for Python 3.14: add it as a resource"
  const fresh = run(t, "check", text, "", data)
  assert.equal(fresh.status, 1)
  assert.ok(fresh.output.split("\n").includes(`error: ${message}`), fresh.output)
  // Core changed, not the pull request, so an old problem does not fail it. The next bump still repairs it.
  const inherited = run(t, "check", text, text, data)
  assert.equal(inherited.status, 0)
  assert.ok(inherited.output.split("\n").includes(`warning: ${message}`), inherited.output)
  const { status, output, text: after } = run(t, "repair", text, text, data)
  assert.equal(status, 0, output)
  assert.doesNotMatch(after, /depends_on "cython"|PYTHONPATH|\n\n\n/)
  assert.match(after, /cython-3\.2\.3\.tar\.gz/)
  assert.match(after, /^ {4}ENV\["NO_CYTHON_COMPILE"\] = "true"$/m)
  assert.deepEqual(buildList(after), ["setuptools", "cython"])
  assert.ok(extraPackages(after).some(entry => entry.startsWith("cython")))
  assert.equal(run(t, "check", after, "", data).status, 0)
  assert.equal(run(t, "repair", after, text, data).text, after)
})

test("the core formula stays when it has the Python", t => {
  const { data, text } = withCython({ python: "3.15" })
  const { output, text: after } = run(t, "repair", text, text, data)
  assert.equal(after, text, output)
  assert.doesNotMatch(run(t, "check", text, "", data).output, /cython formula/)
})

test("pandas: a Meson build can import Cython too, and needs the command of the resource in PATH", t => {
  const pandas = { id: "pandas@3.1.2", backend: "mesonpy" }
  const without = withCython(pandas)
  assert.match(run(t, "check", without.text, "", without.data).output, /^error: pandas 3\.1\.2 needs cython==3\.2\.3 to build/m)
  assert.equal(run(t, "repair", without.text, without.text, without.data).text, without.text)
  const { data, text } = withCython({ ...pandas, prepare: `    ENV.prepend_path "PATH", libexec/"bin"\n` })
  const { status, output, text: after } = run(t, "repair", text, text, data)
  assert.equal(status, 0, output)
  assert.deepEqual(buildList(after), ["setuptools", "cython"])
})

test("a loop that skips resources is not followed", t => {
  const read = skip => python(t, `
f = tool.Formula(${JSON.stringify(formula({ resources: ["click@8.5.1", "flit-core@3.12.0"], build: "flit-core", rest: `    resources.each do |resource|
      ${skip}venv.pip_install resource, build_isolation: false
    end` }))})
print(json.dumps(f.ordered))`)
  assert.equal(read(""), true)
  assert.equal(read(`next if resource.name == "click"\n      `), false)
})

test("a formula that uses the core formula in another way is left alone, or refused when the problem is new", t => {
  const { data, text } = withCython({ prepare: `    ENV["CYTHON"] = Formula["cython"].opt_bin/"cython"\n` })
  const inherited = run(t, "repair", text, text, data)
  assert.equal(inherited.status, 0, inherited.output)
  assert.equal(inherited.text, text)
  assert.match(inherited.output, /^kept the formula for cython, although it lacks this Python: install uses it in an unusual way/m)
  // Also when the reason only shows up while the resource is added.
  const { text: usual } = withCython()
  data.releases.cython = {}
  const late = run(t, "repair", usual, usual, data)
  assert.equal(late.status, 0, late.output)
  assert.equal(late.text, usual)
  assert.match(late.output, /^kept the formula for cython, although it lacks this Python: no release of cython satisfies every package/m)
  const older = text.replaceAll("3.14", "3.15")
  const fresh = run(t, "repair", text, older, data)
  assert.equal(fresh.status, 1)
  assert.match(fresh.output, /^jq 1\.13\.0 needs cython==3\.2\.3 to build, .* add it as a resource by hand$/m)
})

test("terrascope: a tool goes when only a replaced release of another tool needed it", t => {
  const data = invent({
    "hatchling@2.0": { dist: ["tomlkit"] }, "hatchling@1.27.0": {}, "tomlkit@0.15.3": {},
    "babel@2.19.0": { requires: ["hatchling>=1.27,<1.28"] }, "app@1.0": { dist: ["babel"] }, "other@1.0": { dist: ["tomlkit"] },
    "tool@2.0": {},
  })
  const text = (ids, more = "") => formula({ url: data.releases.app["1.0"].url, pypi: `extra_packages: %w[hatchling tomlkit${more}]`, build: "tomlkit hatchling",
    resources: ids.map(id => resource(id, undefined, "", data)) })
  const old = text(["hatchling@2.0", "tomlkit@0.15.3"])
  const { status, output, text: after } = run(t, "repair", text(["babel@2.19.0", "hatchling@2.0", "tomlkit@0.15.3"]), old, data)
  assert.equal(status, 0, output)
  assert.match(output, /^removed tomlkit, which only another release of hatchling needs$/m)
  assert.deepEqual(labels(after), ["babel", "hatchling"])
  assert.deepEqual(buildList(after), ["hatchling"])
  assert.match(after, /extra_packages: "hatchling==1\.27\.0"$/m)
  assert.equal(run(t, "check", after, "", data).status, 0)
  // Something else needs it, or nobody visibly ever did.
  const shared = run(t, "repair", text(["babel@2.19.0", "hatchling@2.0", "other@1.0", "tomlkit@0.15.3"], " other"), old, data)
  assert.equal(shared.status, 0, shared.output)
  assert.ok(labels(shared.text).includes("tomlkit"))
  const unknown = run(t, "repair", text(["babel@2.19.0", "hatchling@2.0", "tomlkit@0.15.3", "tool@2.0"], " tool"), old, data)
  assert.ok(labels(unknown.text).includes("tool"))
  assert.ok(!labels(unknown.text).includes("tomlkit"))
})

test("a loop that stages and edits single resources is followed, and a tag of a GitHub repository is read", t => {
  const rest = `    resources.reject { |resource| build_resources.include?(resource.name) }.each do |resource|
      resource.stage do
        if resource.name == "click"
          inreplace "pyproject.toml", "flit_core", "flit_core"
        end
        venv.pip_install Pathname.pwd, build_isolation: false
      end
    end
    venv.pip_install_and_link buildpath, build_isolation: false`
  const text = formula({ resources: ["click@8.5.1", "flit-core@3.12.0"], build: "flit-core", rest })
    .replace(/^ {2}url ".*"/m, `  url "https://github.com/o/memora.git",\n      tag:      "v0.5.7.21",\n      revision: "0"`)
  const read = python(t, `
f = tool.Formula(${JSON.stringify(text)})
print(json.dumps([f.ordered, f.installs, f.main.url, f.main.readable, f.main.pypi]))`)
  assert.deepEqual(read, [true, ["flit-core", "click", "(main)"], "https://github.com/o/memora/archive/refs/tags/v0.5.7.21.tar.gz", true, false])
})

test("code-review-graph: a hash of resources and their packages is followed", t => {
  const text = formula({ resources: ["click@8.5.1", "flit-core@3.12.0", "mdurl@0.1.2"], build: "flit-core", rest: `    edited = { "mdurl" => "src/mdurl" }
    edited.each do |name, package|
      resource(name).stage do
        inreplace "pyproject.toml", "flit_core", package
        venv.pip_install Pathname.pwd, build_isolation: false
      end
    end
    installed = build_resources + edited.keys
    venv.pip_install resources.reject { |r| installed.include?(r.name) }, build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false` })
  const read = python(t, `
f = tool.Formula(${JSON.stringify(text)})
print(json.dumps([f.ordered, f.installs, sorted(f.edited)]))`)
  assert.deepEqual(read, [true, ["flit-core", "mdurl", "click", "(main)"], ["mdurl"]])
})

test("yarl, propcache and frozenlist: Cython that only the backend in the sdist asks for counts", t => {
  const requires = (code, { backendPath = "packaging", folder = "" } = {}) => python(t, `
packed = io.BytesIO()
with tarfile.open(fileobj=packed, mode="w:gz") as archive:
    def add(name, text):
        member = tarfile.TarInfo("yarl-1.25.1/" + name); member.size = len(text.encode())
        archive.addfile(member, io.BytesIO(text.encode()))
    # The backend can come before pyproject.toml, and other code does not count.
    add("${folder}packaging/pep517_backend/_backend.py", ${JSON.stringify(code)})
    add("${folder}tests/_backend.py", "def get_requires_for_build_wheel(): return ['Cython==0.1']")
    add("${folder}pyproject.toml", """[build-system]
requires = ["expandvars", "setuptools >= 47"]
build-backend = "pep517_backend.hooks"
${backendPath && `backend-path = ["${backendPath}"]`}
""")
def answer(url, read, accept=""):
    packed.seek(0); return read(packed)
index = tool.Index(); index.open = answer
print(json.dumps(index.facts("https://example.org/yarl-1.25.1.tar.gz", "${folder}".rstrip("/"))["requires"]))`)
  const yarl = `def get_requires_for_build_wheel(config_settings=None):
    """Mentions ['Cython >= 9']."""
    c_ext_build_deps = [] if _make_pure_python(config_settings) else ['Cython >= 3.1.2']
    return _setuptools(config_settings=config_settings) + c_ext_build_deps
`
  const declared = ["expandvars", "setuptools >= 47"]
  assert.deepEqual(requires(yarl), [...declared, "Cython >= 3.1.2"])
  assert.deepEqual(requires(yarl, { folder: "python/" }), [...declared, "Cython >= 3.1.2"])
  assert.deepEqual(requires(yarl, { backendPath: "" }), declared)
  // h5py only needs mpi4py for a variant that no formula builds.
  assert.deepEqual(requires(yarl.replace("Cython >= 3.1.2", "mpi4py ==4.1.0")), declared)
})

test("taskdog 0.32.0: hatchling loads every installed plugin, so all of them have to be complete", t => {
  const facts = python(t, `print(json.dumps([tool.facts_from({"pyproject.toml": text})["hatch_plugin"] for text in (
    '[project]\\nname = "x"\\n[project.entry-points.hatch]\\nx = "x.hooks"', '[project]\\nname = "x"')]))`)
  assert.deepEqual(facts, [true, false])
  const data = invent({
    "hatchling@2.0": {}, "readme@1.0": { requires: ["hatchling"], plugin: true },
    "uvdyn@1.0": { requires: ["hatchling"], dist: ["jinja2"], plugin: true }, "jinja2@9.0": { dist: ["markupsafe"] }, "markupsafe@9.0": {},
    "httpcore@1.0": { requires: ["hatchling", "readme"] }, "example@1.0": { requires: ["hatchling"] }, "uvicorn@1.0": { requires: ["hatchling", "uvdyn"] },
  })
  const text = (build, ...packages) => formula({ build, pypi: `${only}extra_packages: %w[hatchling readme uvdyn ${packages.map(id => id.split("@")[0]).join(" ")}]`,
    resources: ["hatchling@2.0", ...packages.filter(id => id < "j"), "jinja2@9.0", "markupsafe@9.0", ...packages.filter(id => id > "j"), "readme@1.0", "uvdyn@1.0"]
      .map(id => resource(id, undefined, "", data)) })
  // markupsafe comes in time for uvicorn, which names uvdyn, but not for httpcore, which only names readme.
  const build = "hatchling readme jinja2 uvdyn"
  const bumped = text(build, "httpcore@1.0", "uvicorn@1.0")
  const { status, output } = run(t, "check", bumped, "", data)
  assert.equal(status, 1)
  assert.match(output, /^error: markupsafe has to be installed before httpcore, because hatchling loads all plugins and one needs jinja2$/m)
  const repaired = run(t, "repair", bumped, text("hatchling readme", "httpcore@1.0"), data)
  assert.equal(repaired.status, 0, repaired.output)
  const order = buildList(repaired.text)
  assert.ok(order.includes("markupsafe") && order.indexOf("markupsafe") < order.indexOf("uvdyn"), `${order}`)
  assert.equal(run(t, "check", repaired.text, "", data).status, 0)
  // hatchling only looks for plugins when a package names one.
  assert.equal(run(t, "check", text(build, "example@1.0", "uvicorn@1.0"), "", data).status, 0)
})

// parllama 0.10.2 (#17123): brew resolved both on Linux and copied them, with the end of their blocks out of line.
function platformBlock(...resources) {
  return `  on_linux do\n${resources.map(text => text.replace(/^(?=.)/gm, "  ")).join("\n")}  end\n`
}
const copied = text => text.replace(/^(?=.)/gm, "  ").replace(/^ +/, "  ")

test("parllama 0.10.2: copies of resources from a platform block go, and their neighbours are not read as missing", t => {
  const data = invent({
    "jeepney@0.9.0": {}, "jinja2@3.1.6": {}, "secretstorage@3.5.0": { dist: ["jeepney"] }, "semantic-version@2.10.0": {},
    "keyring@1.0": { requires: ["jinja2", "semantic-version"], dist: ['secretstorage; sys_platform == "linux"'] },
    "app@1.0": { dist: ["keyring"] },
  })
  const block = id => resource(id, undefined, "", data)
  const shape = { url: data.releases.app["1.0"].url, build: "jinja2 semantic-version", pypi: "extra_packages: %w[jinja2 semantic-version]" }
  const linux = platformBlock(block("jeepney@0.9.0"), block("secretstorage@3.5.0"))
  const main = ["jinja2@3.1.6", "keyring@1.0", "semantic-version@2.10.0"].map(block)
  const text = (list, platform = linux) => formula({ ...shape, resources: list }).replace("  pypi_packages", `${platform}\n  pypi_packages`)
  const old = text(main)
  const bumped = text([copied(block("jeepney@0.9.0")), main[0], main[1], copied(block("secretstorage@3.5.0")), main[2]])
  assert.match(bumped, /^ {2}resource "jeepney" do\n {6}url .*\n {6}sha256 .*\n {4}end\n\n {2}resource "jinja2"/m)

  const checked = run(t, "check", bumped, old, data)
  assert.equal(checked.status, 1)
  assert.deepEqual(checked.output.match(/^error: .*$/gm), ["jeepney", "secretstorage"].map(name => `error: resource "${name}" is defined more than once`))
  const { status, output, text: after } = run(t, "repair", bumped, old, data)
  assert.equal(status, 0, output)
  assert.equal(after, old)
  assert.match(output, /^kept jeepney 0\.9\.0 in its platform block$/m)

  // brew writes a changed release like any other resource, and only there.
  const newer = invent({ "secretstorage@3.6.0": {} })
  const release = resource("secretstorage@3.6.0", undefined, "", newer)
  Object.assign(data.releases.secretstorage, newer.releases.secretstorage)
  Object.assign(data.facts, newer.facts)
  Object.assign(data.dist, newer.dist)
  const updated = run(t, "repair", text([main[0], main[1], release, main[2]]), old, data)
  assert.equal(updated.status, 0, updated.output)
  assert.equal(updated.text, text(main, platformBlock(block("jeepney@0.9.0"), release)))

  // When macOS needs the package as well, the platform block is wrong.
  data.facts[data.releases.keyring["1.0"].url].dist = ["secretstorage"]
  const everywhere = run(t, "repair", bumped, old, data)
  assert.equal(everywhere.status, 1)
  assert.match(everywhere.output, /^jeepney is only a resource for linux, but macos needs it now: move it by hand$/m)
  assert.equal(everywhere.text, bumped)
})

test("a resource that is there twice for another reason is refused", t => {
  const shape = { pypi: `${only}extra_packages: %w[click flit-core]`, build: "flit-core" }
  const twice = formula({ ...shape, resources: ["click@8.5.1", "click@8.5.1", "flit-core@3.12.0"] })
  const { status, output, text } = run(t, "repair", twice, formula({ ...shape, resources: ["click@8.5.1", "flit-core@3.12.0"] }))
  assert.equal(status, 1)
  assert.match(output, /^resource "click" is defined more than once$/m)
  assert.equal(text, twice)
  // Two variants of one platform block, as in user-scanner, are fine.
  const variant = arch => `    on_${arch} do\n${resource("click@8.5.1").replace(/^(?=.)/gm, "    ")}    end\n`
  const variants = formula({ ...shape, resources: ["flit-core@3.12.0"] }).replace("  pypi_packages", `  on_macos do\n${variant("arm")}${variant("intel")}  end\n\n  pypi_packages`)
  assert.doesNotMatch(run(t, "check", variants, "").output, /more than once/)
})

// cartography 0.147.0 (#17380): without pypi_packages brew leaves the resources of a GitHub source alone.
function cartography(version, resources, { pypi = "" } = {}) {
  const dist = {
    "0.146.0": ["boto3>=1.15.1", "aioboto3>=15.0.0", "cryptography>=45.0.0"],
    "0.147.0": ["boto3>=1.40.68", "aiobotocore>=2.26.0", "cryptography>=45.0.0", 'pywin32>=300; sys_platform == "win32"'],
  }
  const data = invent(Object.fromEntries(["boto3@1.40.61", "boto3@1.44.23", "aioboto3@15.5.0", "aiobotocore@2.25.1", "aiobotocore@3.11.0"].map(id => [id, {}])))
  for (const [release, requirements] of Object.entries(dist)) {
    data.facts[`https://github.com/o/cartography/archive/refs/tags/${release}.tar.gz`] =
      { requires: [], dist: requirements, backend: "setuptools.build_meta", own_backend: false, imports: [], empty: false }
  }
  const text = formula({ url: `https://github.com/o/cartography/archive/refs/tags/${version}.tar.gz`, build: "", pypi,
    resources: resources.map(id => resource(id, undefined, "", data)) })
    .replace("  depends_on", `  depends_on "cryptography"\n  depends_on`)
  return { text, data }
}

test("cartography 0.147.0: resources that brew did not refresh have to satisfy the new version", t => {
  const { text: old } = cartography("0.146.0", ["aioboto3@15.5.0", "aiobotocore@2.25.1", "boto3@1.40.61"])
  const { text: bumped, data } = cartography("0.147.0", ["aioboto3@15.5.0", "aiobotocore@2.25.1", "boto3@1.40.61"])
  const reason = "`brew bump` does not refresh the resources of this formula, so update them by hand"
  const messages = [
    `the main source needs boto3>=1.40.68 at run time, but the resource is boto3 1.40.61: ${reason}`,
    `the main source needs aiobotocore>=2.26.0 at run time, but the resource is aiobotocore 2.25.1: ${reason}`,
  ]
  const checked = run(t, "check", bumped, old, data)
  assert.equal(checked.status, 1)
  assert.deepEqual(checked.output.match(/^error: .*$/gm), messages.map(message => `error: ${message}`))
  // Autobump opens no pull request and gives the same reasons.
  const repaired = run(t, "repair", bumped, old, data)
  assert.equal(repaired.status, 1)
  assert.equal(repaired.output, messages.map(message => `${message}\n`).join(""))
  assert.equal(repaired.text, bumped)
  // An old problem does not fail a pull request.
  assert.equal(run(t, "check", bumped, bumped, data).status, 0)
})

test("cartography: the previous version and the repaired bump have no finding", t => {
  for (const [version, ...resources] of [["0.146.0", "aioboto3@15.5.0", "aiobotocore@2.25.1", "boto3@1.40.61"],
    ["0.147.0", "aiobotocore@3.11.0", "boto3@1.44.23"]]) {
    const { text, data } = cartography(version, resources)
    const { status, output } = run(t, "check", text, "", data)
    assert.equal(status, 0, output)
    assert.doesNotMatch(output, /at run time/)
  }
})

test("a runtime requirement without a resource is reported, but only when brew does not refresh the formula", t => {
  const missing = cartography("0.147.0", ["boto3@1.44.23"])
  assert.match(run(t, "check", missing.text, "", missing.data).output,
    /^error: the main source needs aiobotocore>=2\.26\.0 at run time, and there is no resource or formula for it: /m)
  // A formula can share packages that brew then leaves out, as mlx-audio does.
  const refreshed = cartography("0.147.0", ["boto3@1.44.23"], { pypi: "exclude_packages: %w[aiobotocore cryptography]" })
  refreshed.data.releases.cryptography = refreshed.data.releases.boto3
  refreshed.data.dist["cryptography==1.44.23"] = []
  assert.doesNotMatch(run(t, "check", refreshed.text, "", refreshed.data).output, /at run time/)
  // cmake-init and magic-mcp-server: nothing to compare with.
  const silent = cartography("0.147.0", ["boto3@1.40.61"])
  silent.data.facts["https://github.com/o/cartography/archive/refs/tags/0.147.0.tar.gz"].dist = null
  const unknown = run(t, "check", silent.text, "", silent.data)
  assert.equal(unknown.status, 0)
  assert.match(unknown.output, /^note: `brew bump` does not refresh the resources, and the main source does not state/m)
})

test("CI compares changed Python formulae with the first parent", t => {
  const directory = mkdtempSync(join(tmpdir(), "python-resources-"))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const git = (...args) => execFileSync("git", ["-C", directory, "-c", "user.name=t", "-c", "user.email=t@example.invalid", ...args])
  const write = (name, text) => {
    mkdirSync(join(directory, "Formula/x"), { recursive: true })
    writeFileSync(join(directory, "Formula/x", `${name}.rb`), text)
  }
  // Stands in for the checker, which has no network here: it reports what it was asked to compare.
  mkdirSync(join(directory, "bin"))
  execFileSync("cp", [join(__dirname, "check-python-resources.sh"), join(directory, "bin")])
  writeFileSync(join(directory, "bin/python-resources.py"), `#!/bin/bash
[[ -z "\${GH_TOKEN:-}" ]] || exit 9
echo "$2 $(cat "$4" | tr '\\n' ' ')"
case "$2" in *bad.rb) echo "error: calver is missing"; exit 1 ;; *unread.rb) exit 75 ;; esac
`)
  chmodSync(join(directory, "bin/python-resources.py"), 0o755)
  const python = version => `include Language::Python::Virtualenv\n# ${version}\n`
  git("init", "--quiet")
  for (const name of ["good", "bad", "unread"]) write(name, python("old"))
  write("rust", "old\n")
  git("add", ".")
  git("commit", "--quiet", "-m", "base")
  for (const name of ["good", "bad", "unread", "added"]) write(name, python("new"))
  write("rust", "new\n")
  git("add", ".")
  git("commit", "--quiet", "-m", "change")
  // The labels that GitHub has now; "fails" stands for an unreadable answer.
  writeFileSync(join(directory, "bin/gh"), `#!/bin/bash
[[ "$*" == "api repos/o/r/issues/7/labels "* && "$LABELS" != fails ]] || exit 1
printf '%s\\n' $LABELS
`)
  chmodSync(join(directory, "bin/gh"), 0o755)
  const check = (formulae, labels = "") => spawnSync(join(directory, "bin/check-python-resources.sh"), [], {
    cwd: directory, encoding: "utf8",
    env: { ...process.env, PATH: `${join(directory, "bin")}:${process.env.PATH}`, FORMULAE: formulae, LABELS: labels,
      GH_TOKEN: "token", GITHUB_REPOSITORY: "o/r", PR_NUMBER: "7" },
  })
  const good = check("chenrui333/tap/good,chenrui333/tap/rust,chenrui333/tap/unread,chenrui333/tap/added,")
  assert.equal(good.status, 0, good.stderr)
  assert.match(good.stdout, /^Formula\/x\/good\.rb include Language::Python::Virtualenv # old $/m)
  assert.match(good.stdout, /^Formula\/x\/added\.rb $/m)
  assert.match(good.stdout, /^::warning file=Formula\/x\/unread\.rb::/m)
  assert.doesNotMatch(good.stdout, /rust/)
  const bad = check("chenrui333/tap/bad,chenrui333/tap/good,")
  assert.equal(bad.status, 1)
  assert.match(bad.stdout, /^::error file=Formula\/x\/bad\.rb::calver is missing$/m)
  assert.match(bad.stdout, /good\.rb/)
  // A label that somebody added after the first attempt works in a rerun.
  assert.equal(check("chenrui333/tap/bad,", "bump CI-skip-python-resources").status, 0)
  assert.equal(check("chenrui333/tap/bad,", "CI-skip-python-resources-not").status, 1)
  assert.equal(check("chenrui333/tap/bad,", "fails").status, 1)
})
