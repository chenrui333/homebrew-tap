const assert = require("node:assert/strict")
const { execFileSync, spawn, spawnSync } = require("node:child_process")
const { once } = require("node:events")
const { mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } = require("node:fs")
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

// The parts of a Linux library or program that the report reads. `versions` are [library, version] pairs.
function elf(needs, { versions = [], own, defines = [], machine = 62, text = "" } = {}) {
  let strings = "\0"
  const add = value => {
    strings += `${value}\0`
    return strings.length - value.length - 1
  }
  const u32 = (...values) => Buffer.from(new Uint32Array(values).buffer)
  const u64 = (...values) => Buffer.from(new BigUint64Array(values.map(BigInt)).buffer)
  const dynamic = u64(...needs.flatMap(name => [1, add(name)]), ...(own ? [14, add(own)] : []), 0, 0)
  // Verneed { version|count, file, first item, next } and its Vernaux { hash, flags|other, name, next }
  const required = Buffer.concat(versions.map(([file, version]) =>
    u32(1 | (1 << 16), add(file), 16, 32, 0, 0, add(version), 0)))
  // Verdef { version|flags, index|count, hash, first item, next } and its Verdaux { name, next }
  const defined = Buffer.concat(defines.map(version => u32(1, 1 | (1 << 16), 0, 20, 28, add(version), 0)))
  add(text)
  const contents = [[3, Buffer.from(strings), 0, 0], [6, dynamic, 1, 0], [0x6ffffffe, required, 1, versions.length],
    [0x6ffffffd, defined, 1, defines.length]]
  const header = Buffer.alloc(64)
  header.write("\x7fELF\x02\x01\x01", "latin1")
  header.writeUInt16LE(machine, 18)
  let offset = 64
  const table = [Buffer.alloc(64)]
  for (const [kind, data, link, info] of contents) {
    table.push(Buffer.concat([u32(0, kind), u64(0, 0, offset, data.length), u32(link, info), u64(1, 0)]))
    offset += data.length
  }
  header.writeBigUInt64LE(BigInt(offset), 40)
  header.writeUInt16LE(64, 58)
  header.writeUInt16LE(table.length, 60)
  return Buffer.concat([header, ...contents.map(([, data]) => data), ...table])
}

// The same for macOS: library paths, and those that it can start without.
function macho(needs, optional = []) {
  const commands = [...needs.map(path => [0xc, path]), ...optional.map(path => [0x80000018, path])].map(([command, path]) => {
    const data = Buffer.alloc(24 + Math.ceil((path.length + 1) / 8) * 8)
    data.writeUInt32LE(command, 0)
    data.writeUInt32LE(data.length, 4)
    data.writeUInt32LE(24, 8)
    data.write(path, 24)
    return data
  })
  const header = Buffer.alloc(32)
  header.writeUInt32LE(0xfeedfacf, 0)
  header.writeUInt32LE(commands.length, 16)
  return Buffer.concat([header, ...commands])
}

// Publishes one bottle per formula below a file:// root, in the layout of the registry.
// bottles: { name: { depends, built: { dependency: { version, compatibility } }, files: { path: content or { target } }, tag, registry } }
function drift(t, bottles, core, run = (args) => spawnSync(tool, args, { encoding: "utf8" })) {
  const root = mkdtempSync(join(tmpdir(), "shared-python-"))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  const archive = (name, files) => {
    for (const [file, content] of Object.entries(files)) {
      const path = join(root, "kegs", name, "1.0", file)
      mkdirSync(dirname(path), { recursive: true })
      if (content.target) symlinkSync(content.target, path)
      else writeFileSync(path, content)
    }
    execFileSync("tar", ["czf", join(root, `${name}.tar.gz`), "-C", join(root, "kegs"), name])
    return join(root, `${name}.tar.gz`)
  }
  const digest = "a".repeat(64)
  mkdirSync(join(root, "tap/Formula"), { recursive: true })
  for (const [name, { depends = "", built, files, tag = "x86_64_linux", registry = pathToFileURL(join(root, "registry")).href }] of Object.entries(bottles)) {
    const image = join(root, "registry", name)
    for (const directory of ["tags", "manifests", "blobs"]) mkdirSync(join(image, directory), { recursive: true })
    const bottle = archive(name, files)
    const tab = { runtime_dependencies: Object.entries(built).map(([full_name, { version, compatibility }]) =>
      ({ full_name, version, ...(compatibility && { compatibility_version: compatibility }) })) }
    const annotations = { "sh.brew.bottle.digest": digest, "sh.brew.tab": JSON.stringify(tab) }
    // Python up to 3.14 takes the query of a file URL for a part of the name.
    for (const list of ["list", "list?n=1000"]) writeFileSync(join(image, "tags", list), JSON.stringify({ tags: ["0.9", "1.0"] }))
    writeFileSync(join(image, "manifests/1.0"), JSON.stringify({ manifests: [{ annotations }] }))
    execFileSync("cp", [bottle, join(image, `blobs/sha256:${digest}`)])
    writeFileSync(join(root, `tap/Formula/${name}.rb`), `  bottle do
    root_url "${registry}"
    sha256 cellar: :any, ${tag}: "${digest}"
  end
${Object.keys(built).map(dependency => `  depends_on "${dependency}"${depends}\n`).join("")}`)
  }
  const entries = Object.entries(core).map(([name, { version, compatibility = 1, files, tag = "all" }]) => ({
    name, versions: { stable: version }, compatibility_version: compatibility,
    bottle: files ? { stable: { files: { [tag]: { url: pathToFileURL(archive(name, files)).href } } } } : {},
  }))
  writeFileSync(join(root, "core.json"), JSON.stringify(entries))
  const { status, stdout, stderr } = run(["--core", join(root, "core.json"), join(root, "tap")], root)
  assert.equal(stderr, "")
  const [broken, candidates = ""] = stdout.split("## Bottles")[1].split("These may need a rebuild")
  const rows = text => text.split("\n").filter(line => /^\| (?!formula|---)/.test(line))
  return { status, stdout, broken: rows(broken), rows: rows(candidates) }
}


test("fails for a bottle that needs a library which core replaced", (t) => {
  const { status, broken, rows } = drift(t, {
    old: { built: { arrow: { version: "25.0", compatibility: 3 } }, files: { "lib/a.so": elf(["libarrow.so.2500", "libc.so.6"]) } },
    current: { built: { arrow: { version: "26.0", compatibility: 4 } }, files: { "lib/a.so": elf(["libarrow.so.2600"]) } },
  }, { arrow: { version: "26.0", compatibility: 4, files: { "lib/libarrow.so.2600": "" } } })
  assert.deepEqual([broken, rows], [["| old | 25.0 | arrow 26.0 | `libarrow.so.2500` is gone |"], []])
  assert.equal(status, 3)
})

test("fails for a bottle that needs a symbol version which core replaced", (t) => {
  const built = { onnx: { version: "1.31", compatibility: 11 } }
  const needs = version => ({ "bin/demo": elf(["libonnx.so.1"], { versions: [["libonnx.so.1", version], ["libc.so.6", "GLIBC_2.38"]] }) })
  const { status, broken, rows } = drift(t, {
    old: { built, files: needs("VERS_1.31") }, compatible: { built, files: needs("VERS_1.0") },
  }, { onnx: { version: "1.32", compatibility: 12, files: {
    "lib/libonnx.so.1.32": elf([], { own: "libonnx.so.1", defines: ["VERS_1.0", "VERS_1.32"] }), "lib/libonnx.so.1": "" } } })
  assert.deepEqual(broken, ["| old | 1.31 | onnx 1.32 | `libonnx.so.1` has no `VERS_1.31` |"])
  assert.deepEqual(rows, ["| compatible | 1.31 | onnx 1.32 | `libonnx.so.1` |"])
  assert.equal(status, 3)
})

test("compares macOS bottles with the macOS bottle of core", (t) => {
  const built = { proto: { version: "36.2", compatibility: 7 } }
  const path = version => `@@HOMEBREW_PREFIX@@/opt/proto/lib/libproto.${version}.dylib`
  const files = { "lib/libproto.37.dylib": "" }
  const mac = { built, tag: "arm64_tahoe" }
  const { broken, rows } = drift(t, {
    old: { ...mac, files: { "bin/a": macho([path(36), "/usr/lib/libproto.9.dylib"]) } },
    fine: { ...mac, files: { "bin/a": macho([path(37)]) } },
    optional: { ...mac, files: { "bin/a": macho([], [path(36)]) } },
  }, { proto: { version: "37.1", compatibility: 9, files, tag: "arm64_tahoe" } })
  assert.deepEqual(broken, ["| old | 36.2 | proto 37.1 | `libproto.36.dylib` is gone |"])
  assert.deepEqual(rows, ["| fine | 36.2 | proto 37.1 | `libproto.37.dylib` |"])

  // Without a core bottle for the platform there is no proof.
  const other = drift(t, { old: { ...mac, files: { "bin/a": macho([path(36)]) } } },
    { proto: { version: "37.1", compatibility: 9, files: { "lib/libproto.so.37": "" }, tag: "x86_64_linux" } })
  assert.deepEqual([other.broken, other.rows, other.status], [[], ["| old | 36.2 | proto 37.1 | `libproto.36.dylib` |"], 0])
})

test("does not blame core for libraries that come from elsewhere", (t) => {
  const built = { "ssl@4": { version: "4.0", compatibility: 1 } }
  const old = elf(["libssl.so.3"])
  const { status, broken } = drift(t, {
    bundled: { built, files: { "bin/demo": old, "lib/libssl.so.3": elf([], { own: "libssl.so.3" }) } },
    foreign: { built, files: { "prebuilds/arm64/demo": elf(["libssl.so.3"], { machine: 183 }) } },
    mentioned: { built, files: { "bin/demo": elf(["libc.so.6"], { text: "libssl.so.3" }) } },
    sibling: { built: { ...built, "ssl@3": { version: "3.5", compatibility: 1 } }, files: { "bin/demo": old } },
  }, {
    "ssl@4": { version: "4.1", compatibility: 2, files: { "lib/libssl.so.4": "" } },
    "ssl@3": { version: "3.5", files: { "lib/libssl.so.3": "" } },
  })
  assert.deepEqual([broken, status], [[], 0])
})

test("looks through links to a core library, but not to the bottle's own", (t) => {
  const built = { torch: { version: "2.15", compatibility: 3 } }
  const demo = elf(["libtorch.so.15"])
  const { broken } = drift(t, {
    core: { built, files: { "bin/demo": demo, "lib/libtorch.so.15": { target: "../../../torch/2.15/lib/libtorch.so.15" } } },
    own: { built, files: { "bin/demo": demo, "lib/libtorch.so.15": { target: "../libexec/libtorch.so.15.1" } } },
  }, { torch: { version: "2.16", compatibility: 4, files: { "lib/libtorch.so.16": "" } } })
  assert.deepEqual(broken, ["| core | 2.15 | torch 2.16 | `libtorch.so.15` is gone |"])
})

test("skips damaged binaries and still compares the others", (t) => {
  const good = elf(["libonnx.so.1"])
  const loose = Buffer.from(good)
  loose.writeUInt32LE(0xffffff, loose.length - 4 * 64 + 40) // the dynamic section names a string table that is not there
  const cut = { "bin/a": good.subarray(0, 40), "bin/b": good.subarray(0, 200), "bin/c": loose, "bin/d": macho(["/opt/x/liba.dylib"]).subarray(0, 40) }
  const { broken, status } = drift(t, {
    demo: { built: { onnx: { version: "1.0", compatibility: 1 } }, files: { ...cut, "bin/demo": elf(["libonnx.so.0"]) } },
  }, { onnx: { version: "2.0", compatibility: 2, files: { "lib/libonnx.so.1": elf([], { own: "libonnx.so.1" }).subarray(0, 100) } } })
  assert.deepEqual([broken, status], [["| demo | 1.0 | onnx 2.0 | `libonnx.so.0` is gone |"], 3])
})

test("compares major versions when an older bottle has no compatibility version", (t) => {
  const files = { "bin/demo": elf(["libonnx.so.1"]) }
  const { status, rows } = drift(t, {
    major: { built: { onnx: { version: "1.9" } }, files },
    minor: { built: { onnx: { version: "2.0" } }, files },
  }, { onnx: { version: "2.1", compatibility: 5, files: { "lib/libonnx.so.1": "" } } })
  assert.deepEqual(rows, ["| major | 1.9 | onnx 2.1 | `libonnx.so.1` |"])
  assert.equal(status, 0)
})

test("leaves out bottles that do not link to the changed library", (t) => {
  const built = { onnx: { version: "1.0", compatibility: 1 } }
  const { broken, rows } = drift(t, {
    script: { built, files: { "bin/demo": "libonnx.so.1\0" } },
    tool: { built, files: { "bin/demo": elf(["libother.so.1"]) } },
    build: { built, depends: " => :build", files: { "bin/demo": elf(["libonnx.so.0"]) } },
  }, { onnx: { version: "2.0", compatibility: 2, files: { "lib/libonnx.so.1": "" } } })
  assert.deepEqual([broken, rows], [[], []])
})

test("lists Node.js addons that were built for another major version", (t) => {
  const built = version => ({ node: { version, compatibility: 1 } })
  const addon = text => elf(["libc.so.6"], { text })
  const files = { "libexec/v8.node": addon("_ZN2v87Isolate10GetCurrentEv"), "libexec/napi.node": addon("napi_create_object") }
  const { status, rows } = drift(t, {
    old: { built: built("24.7.0"), files },
    portable: { built: built("24.7.0"), files: { "napi.node": files["libexec/napi.node"], "x.abi137.node": addon("node_register_module_v137") } },
    current: { built: built("26.1.0"), files },
  }, { node: { version: "26.15.1" } })
  assert.deepEqual(rows, ["| old | 24.7.0 | node 26.15.1 | `v8.node` |"])
  assert.equal(status, 0)
})

test("reads each bottle only once with --cache", (t) => {
  const bottles = { old: { built: { arrow: { version: "25.0", compatibility: 3 } }, files: { "lib/a.so": elf(["libarrow.so.25"]) } } }
  const core = { arrow: { version: "26.0", compatibility: 4, files: { "lib/libarrow.so.26": "" } } }
  const { broken, status } = drift(t, bottles, core, (args, root) => {
    const cached = [...args, "--cache", join(root, "cache/results.json")]
    assert.equal(spawnSync(tool, cached).status, 3)
    rmSync(join(root, "registry"), { recursive: true })
    rmSync(join(root, "arrow.tar.gz"))
    return spawnSync(tool, cached, { encoding: "utf8" })
  })
  assert.deepEqual([broken, status], [["| old | 25.0 | arrow 26.0 | `libarrow.so.25` is gone |"], 3])
})

// A registry that answers every request with 403, as GHCR does for private packages.
async function refusingRegistry(t) {
  const server = spawn("python3", ["-c", `
from http.server import BaseHTTPRequestHandler, HTTPServer
class Refuse(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_error(403)
    def log_message(self, *args):
        pass
server = HTTPServer(("127.0.0.1", 0), Refuse)
print(server.server_port, flush=True)
server.serve_forever()`], { stdio: ["ignore", "pipe", "inherit"] })
  t.after(() => server.kill())
  const [port] = await once(server.stdout, "data")
  return `http://127.0.0.1:${String(port).trim()}`
}

const linked = { built: { onnx: { version: "1.0", compatibility: 1 } }, files: { "bin/demo": elf(["libonnx.so.1"]) } }
const onnx = { version: "2.0", compatibility: 2, files: { "lib/libonnx.so.1": "" } }

test("counts private packages and still compares the others", async (t) => {
  const { status, stdout, rows } = drift(t, { open: linked, hidden: { ...linked, registry: await refusingRegistry(t) } }, { onnx })
  assert.deepEqual(rows, ["| open | 1.0 | onnx 2.0 | `libonnx.so.1` |"])
  assert.match(stdout, /^1 formulae with a private package were not compared/m)
  assert.equal(status, 0)
})

test("fails when the registry refuses every package", async (t) => {
  const { status, stdout } = drift(t, { hidden: { ...linked, registry: await refusingRegistry(t) } }, { onnx })
  assert.match(stdout, /Could not compare the bottles: the registry refused all 1 packages/)
  assert.equal(status, 75)
})

test("fails when the registry is unreachable, also if a formula is affected", (t) => {
  const affected = { ...linked, registry: "file:///nonexistent", depends: `
  resource "torch" do
    version "1.0"
  end
    resource("torch").version != Formula["onnx"].version` }
  const { status, stdout } = drift(t, { affected }, { onnx })
  assert.match(stdout, /^\| affected \| torch 1\.0 \| onnx \| 2\.0 \|$/m)
  assert.match(stdout, /Could not compare the bottles: file:/)
  assert.equal(status, 75)
})

// Runs the whole report for openspecui 25.0.0 with the given core version. sources: { version: its openspec-compat.ts }.
function openspec(t, current, sources, latest = "25.0.0") {
  const root = mkdtempSync(join(tmpdir(), "openspec-"))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  mkdirSync(join(root, "Formula"))
  writeFileSync(join(root, "Formula/openspecui.rb"), `  url "https://github.com/jixoai/openspecui/archive/refs/tags/openspecui%4025.0.0.tar.gz"\n`)
  writeFileSync(join(root, "core.json"), JSON.stringify([{ name: "openspec", versions: { stable: current }, bottle: {} }]))
  const { status, stdout, stderr } = spawnSync("python3", ["-c", `
import importlib.util, io, json, sys
spec = importlib.util.spec_from_file_location("report", sys.argv[1])
report = importlib.util.module_from_spec(spec)
spec.loader.exec_module(report)
sources, latest = json.loads(sys.argv[2])
pages = {report.OPENSPEC_RANGE.format(v): text for v, text in sources.items()}
pages[report.OPENSPECUI_LATEST] = json.dumps({"version": latest})
def fetch(url, read, accept=None):
    if url == report.OPENSPECUI_LATEST and latest is None:
        raise ConnectionError(f"{url}: timed out")
    if url not in pages:
        raise report.Private(url)
    return read(io.BytesIO(pages[url].encode()))
report.fetch = fetch
sys.argv[1:] = sys.argv[3:]
sys.exit(report.main())`, tool, JSON.stringify([sources, latest]), "--core", join(root, "core.json"), root], { encoding: "utf8" })
  assert.equal(stderr, "")
  return { status, stdout }
}
const accepts = range => `export const OPENSPEC_CLI_MIN_VERSION = '1.0.0'\nexport const OPENSPEC_CLI_ACCEPTED_RANGE = '${range}'\n`
const sources = { "25.0.0": accepts(">=2.5.0 <2.10.0") }

test("accepts every openspec inside the range of the packaged openspecui", (t) => {
  for (const current of ["2.5.0", "2.9.12"]) {
    const { status, stdout } = openspec(t, current, sources, "26.0.0")
    assert.match(stdout, new RegExp(`^openspecui 25\\.0\\.0 accepts openspec ${current} of core\\.$`, "m"))
    assert.equal(status, 0)
  }
})

test("reports an openspec outside the range, and whether a bump helps", (t) => {
  const outside = (version, advice) => `openspecui 25.0.0 accepts openspec \`>=2.5.0 <2.10.0\`, but core has ${version}. ${advice}`
  const newer = openspec(t, "2.10.0", { ...sources, "26.0.0": accepts(">=2.10.0 <2.11.0") }, "26.0.0")
  assert.ok(newer.stdout.includes(outside("2.10.0", "openspecui 26.0.0 accepts it: bump the formula.")), newer.stdout)
  assert.equal(newer.status, 3)
  for (const [current, more, latest] of [
    ["2.4.9", {}, "25.0.0"], ["2.10.0", { "25.0.1": sources["25.0.0"] }, "25.0.1"],
  ]) {
    const { status, stdout } = openspec(t, current, { ...sources, ...more }, latest)
    assert.ok(stdout.includes(outside(current, `The latest openspecui, ${latest}, does not accept it either: wait for upstream.`)), stdout)
    assert.equal(status, 3)
  }
})

test("still reports the mismatch when the latest openspecui cannot be checked", (t) => {
  for (const [latest, reason] of [
    [null, /registry\.npmjs\.org\/openspecui\/latest: timed out/], ["26.0.0", /openspecui%4026\.0\.0/],
    ["26.0.0-beta.1", /cannot order the version 26\.0\.0-beta\.1/],
  ]) {
    const { status, stdout } = openspec(t, "2.10.0", sources, latest)
    assert.match(stdout, /but core has 2\.10\.0\. The latest openspecui could not be checked: /)
    assert.match(stdout, reason)
    assert.equal(status, 3)
  }
})

test("does not compare a prerelease in core, and still finishes the report", (t) => {
  const { status, stdout } = openspec(t, "2.6.0-beta.1", sources)
  assert.match(stdout, /^Could not compare the versions: this check cannot order the version 2\.6\.0-beta\.1$/m)
  assert.match(stdout, /^## Bottles and the libraries of core$/m)
  assert.equal(status, 75)
})

test("fails when the range of openspecui cannot be found, and still finishes the report", (t) => {
  for (const text of ["export const OPENSPEC_CLI_TARGET_SERIES = '2.5'\n", accepts("^2.5.0"), undefined]) {
    const { status, stdout } = openspec(t, "2.5.0", { "25.0.0": text })
    assert.match(stdout, /^Could not compare the versions: .*openspecui/m)
    assert.match(stdout, /^## Bottles and the libraries of core$/m)
    assert.equal(status, 75)
  }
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
    `#!/usr/bin/env bash\nexec "${tool}" "$@" --core core.json .\n`, { mode: 0o755 })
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
