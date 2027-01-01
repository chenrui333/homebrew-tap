#!/usr/bin/env python3
"""List formulae whose Python is no longer supported by a Homebrew/core formula that they share.

  shared-python-report.py [--core FILE_OR_URL] [--cache FILE] [TAP]

`depends_on "pydantic" => :no_linkage` shares core's package instead of vendoring it. When core drops an old
Python, the installed formula stops working although nothing in this tap changed. Core's dependency lists only
tell which formulae to look at (certifi, for example, lists one Python and ships its module for four), so the
answer comes from the file list of the current bottle. Bottles are streamed; nothing is unpacked or installed.

It also compares bottles with a core dependency whose compatibility_version changed since they were built. A
bottle is affected when it needs a library or a symbol version that core no longer has. Other bottles that link to
such a library, or contain Node.js addons for another major version, are only listed as candidates.

openspecui only works with the `openspec` versions that its source names, so that range is compared with core too.

--cache keeps what was read from each bottle, by digest, so that a later run only downloads new ones.

Exit status: 0 no formula is affected at run time, 3 at least one is, 75 core, a bottle or the range of openspecui
could not be read (also when another part of the report is complete).
Python itself exits with 1 when this script crashes, so 1 never means a result.
"""
import argparse
import collections
import concurrent.futures
import json
import pathlib
import posixpath
import re
import struct
import sys
import tarfile
import time
import urllib.error
import urllib.request

# What parsing a damaged binary raises. The loader cannot use such a file either, so it is skipped.
DAMAGED = (struct.error, ValueError, IndexError)
MACHO = b"\xcf\xfa\xed\xfe"
CORE = "https://formulae.brew.sh/api/formula.json"
# Each release of openspecui names the `openspec` versions that it accepts here.
OPENSPEC_RANGE = ("https://raw.githubusercontent.com/jixoai/openspecui/refs/tags/openspecui%40{}"
                  "/packages/core/src/openspec-compat.ts")
OPENSPECUI_LATEST = "https://registry.npmjs.org/openspecui/latest"
# Build tools that formulae only run as a command, which brings its own Python.
COMMANDS = {"meson"}
# How a formula says that it builds an extension against the libraries of a core formula.
SAME_VERSION = re.compile(r'resource\("([^"]+)"\)\.version != Formula\["([^"]+)"\]\.version')


class Formula:
    def __init__(self, text):
        self.text = text
        self.depends = {}  # name => needed at run time
        for name, tags in re.findall(r'^ *depends_on "([^"]+)"([^#\n]*)', text, re.M):
            self.depends[name] = self.depends.get(name, False) or not re.search(r":(build|test)\b", tags)
        pythons = {n.partition("@")[2]: runtime for n, runtime in self.depends.items() if n.startswith("python@")}
        # A second Python that only helps with the build has its own packages.
        self.pythons = {v for v, runtime in pythons.items() if runtime} or set(pythons)

    def uses(self, name, directory):
        """Whether modules in this directory of a dependency are visible. Those in libexec need a reference."""
        return directory == "lib" or bool(re.search(rf'formula_opt_(libexec|prefix)\("{re.escape(name)}"\)', self.text))


class Private(Exception):
    """A package that anonymous users cannot read."""


def fetch(url, read, accept="*/*"):
    request = urllib.request.Request(url, headers={"User-Agent": "chenrui333/homebrew-tap", "Accept": accept})
    if url.startswith("https://ghcr.io/"):
        request.add_unredirected_header("Authorization", "Bearer QQ==")  # anonymous access
    for delay in (2, 10, None):
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return read(response)
        except (OSError, EOFError, ValueError, tarfile.TarError) as error:
            if isinstance(error, urllib.error.HTTPError) and error.code in (401, 403, 404):
                raise Private(url) from error
            if delay is None:
                raise ConnectionError(f"{url}: {error}") from error
            time.sleep(delay)


def modules(response):
    """[directory, Python version] that a bottle has packages for."""
    found = set()
    with tarfile.open(fileobj=response, mode="r|gz") as bottle:
        for member in bottle:
            match = re.match(r"[^/]+/[^/]+/(lib|libexec/lib)/python(3\.\d+)/site-packages/.", member.name)
            if match:
                found.add((match[1].partition("/")[0], match[2]))
    return sorted(found)


def pythons_in_core(entry):
    names = [d for key in ("dependencies", "build_dependencies", "test_dependencies") for d in entry.get(key, [])]
    return {n.partition("@")[2] for n in names if n.startswith("python@")}


def listing(versions):
    return ", ".join(sorted(versions, key=lambda v: [int(n) for n in v.split(".")]))


def report(tap, core, memory):
    names = {alias: entry["name"] for entry in core for alias in entry.get("aliases", []) + entry.get("oldnames", [])}
    core = {entry["name"]: entry for entry in core}
    formulae = {path.stem: Formula(path.read_text()) for path in sorted(tap.glob("Formula/**/*.rb"))}
    if not core or not formulae:
        raise ConnectionError("no formulae to compare")

    candidates = []
    for name, formula in formulae.items():
        for dependency in formula.depends:
            entry = core.get(names.get(dependency, dependency))
            if not entry or dependency in COMMANDS or dependency.startswith("python@"):
                continue
            if listed := pythons_in_core(entry):
                candidates += [(name, python, dependency, entry) for python in formula.pythons - listed]

    def shipped(entry):
        url = bottle_url(entry)
        return memory.fetch(url, modules) if url else []

    entries = {entry["name"]: entry for *_, entry in candidates}
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        contents = dict(zip(entries, pool.map(shipped, entries.values())))

    found = collections.defaultdict(list)
    for name, python, dependency, entry in candidates:
        formula = formulae[name]
        versions = {v for directory, v in contents[entry["name"]] if formula.uses(dependency, directory)}
        if versions and python not in versions:
            found[formula.depends[dependency]].append((name, python, dependency, listing(versions)))

    for name, formula in formulae.items():
        # Packages that one formula of this tap shares with another.
        for dependency, runtime in formula.depends.items():
            other = formulae.get(dependency.removeprefix("chenrui333/tap/"))
            if other and other.pythons and formula.pythons and formula.uses(dependency, "libexec"):
                found[runtime] += [(name, python, dependency, listing(other.pythons))
                                   for python in formula.pythons - other.pythons]
        for resource, library in SAME_VERSION.findall(formula.text):
            block = re.search(rf'^ *resource "{re.escape(resource)}" do\n(.*?)^ *end$', formula.text, re.M | re.S)
            version = block and re.search(r'^ *(?:version "|url "\S*?[/v-])(\d+(?:\.\d+)+)', block[1], re.M)
            current = core[names.get(library, library)]["versions"]["stable"]
            if version and version[1] != current:
                found[True].append((name, f"{resource} {version[1]}", library, current))
    return found


def bottle_url(entry, tag="x86_64_linux", other=True):
    """The bottle for a platform, or any bottle if `other` is allowed and there is none."""
    files = entry["bottle"].get("stable", {}).get("files", {})
    bottle = files.get("all") or files.get(tag) or (next(iter(files.values()), None) if other else None)
    return bottle and bottle["url"]


def stem(library):
    return re.split(r"\.(?:\d|so|dylib)", library)[0]


def string(data, offset):
    return data[offset:data.index(b"\0", offset)].decode("utf-8", "replace")


def read_elf(data):
    """What a Linux binary needs and defines: (libraries, (library, version) pairs, own name, versions)."""
    start, (size, count) = struct.unpack_from("<Q", data, 40)[0], struct.unpack_from("<HH", data, 58)
    sections = [struct.unpack_from("<IIQQQQIIQQ", data, start + i * size) for i in range(count)] if start else []
    needs, versions, own, defined = [], [], None, []
    for _, kind, _, _, offset, length, link, entries, _, _ in sections:
        if kind == 6:  # dynamic
            for tag, value in struct.iter_unpack("<QQ", data[offset:offset + length]):
                if tag == 1:
                    needs.append(string(data, sections[link][4] + value))
                elif tag == 14:
                    own = string(data, sections[link][4] + value)
        elif kind == 0x6FFFFFFE:  # versions that it needs
            for _ in range(entries):
                _, number, file, first, following = struct.unpack_from("<HHIII", data, offset)
                item = offset + first
                for _ in range(number):
                    _, flags, _, name, step = struct.unpack_from("<IHHII", data, item)
                    if not flags & 2:  # weak
                        versions.append((string(data, sections[link][4] + file), string(data, sections[link][4] + name)))
                    item += step
                offset += following
        elif kind == 0x6FFFFFFD:  # versions that it defines
            for _ in range(entries):
                first, following = struct.unpack_from("<II", data, offset + 12)
                name = struct.unpack_from("<I", data, offset + first)[0]
                defined.append(string(data, sections[link][4] + name))
                offset += following
    return needs, versions, own, defined


def read_macho(data):
    """The paths of the libraries that a macOS binary cannot start without."""
    needs, offset = [], 32
    for _ in range(struct.unpack_from("<I", data, 16)[0]):
        command, size = struct.unpack_from("<II", data, offset)
        if command in (0xC, 0x8000001F):
            needs.append(string(data, offset + struct.unpack_from("<I", data, offset + 8)[0]))
        offset += size
    return needs


def binary(file, tag):
    """The content of a file if it is a binary for the platform of the bottle, not one that is shipped for others."""
    magic, machine = {"x86_64_linux": (b"\x7fELF", 62), "arm64_linux": (b"\x7fELF", 183)}.get(tag, (MACHO, None))
    start = file.read(20)
    if start[:4] == magic and machine in (None, int.from_bytes(start[18:20], "little")):
        return start + file.read()


def in_keg(member):
    """Whether a file is in the bottle itself, and not a link to another formula."""
    path = member.name
    if member.issym():
        path = posixpath.normpath(posixpath.join(posixpath.dirname(path), member.linkname))
    return path.split("/")[:2] == member.name.split("/")[:2]


def is_library(name):
    return re.match(r"lib.*\.(so|dylib)(\.|$)", name)


def core_libraries(response):
    """The library names in a core bottle, and the symbol versions that each Linux library defines."""
    names, versions = set(), {}
    with tarfile.open(fileobj=response, mode="r|gz") as bottle:
        for member in bottle:
            name = member.name.rpartition("/")[2]
            if not is_library(name):
                continue
            names.add(name)
            if member.isfile() and (data := bottle.extractfile(member).read())[:4] == b"\x7fELF":
                try:
                    *_, own, defined = read_elf(data)
                except DAMAGED:
                    continue
                versions[own or name] = defined
    return {"names": sorted(names), "versions": versions}


def native_code(response, tag):
    """What the binaries of a bottle need from elsewhere, and its Node.js addons that use V8 directly."""
    needs, versions, own, addons = set(), set(), set(), set()
    with tarfile.open(fileobj=response, mode="r|gz") as bottle:
        for member in bottle:
            name = member.name.rpartition("/")[2]
            if is_library(name) and in_keg(member):
                own.add(name)
            data = member.isfile() and binary(bottle.extractfile(member), tag)
            if not data:
                continue
            try:
                libraries, required, *_ = read_elf(data) if data[:4] != MACHO else (read_macho(data), [])
            except DAMAGED:
                continue
            needs.update(path for path in libraries if not path.startswith(("/usr/lib/", "/System/")))
            versions.update(required)
            # Addons with `abi` in their name are one of several builds; Node-API addons work with every version.
            if name.endswith(".node") and ".abi" not in name and re.search(rb"node_register_module_v\d|_ZNK?2v8", data):
                addons.add(name)
    return {"needs": sorted(n for n in needs if n.rpartition("/")[2] not in own),
            "versions": sorted(v for v in versions if v[0] not in own), "addons": sorted(addons)}


class Bottle:
    """The published bottle of a formula: its URL and the dependencies that it was built with."""

    def __init__(self, name, text, memory):
        root = re.search(r'^    root_url "([^"]+)"', text, re.M)[1]
        self.image = f"{root}/{name.replace('@', '/').replace('+', 'x')}"
        digests = dict(re.findall(r'^    sha256 .*?(\w+): +"([0-9a-f]{64})"', text, re.M))
        self.tag = "x86_64_linux" if "x86_64_linux" in digests else next(iter(digests))
        self.digest, self.memory = digests[self.tag], memory

    def built_with(self):
        return self.memory.get(f"dependencies {self.image}@{self.digest}", self.dependencies)

    def dependencies(self):
        index = "application/vnd.oci.image.index.v1+json"
        for tag in reversed(fetch(f"{self.image}/tags/list?n=1000", json.load)["tags"]):
            for manifest in fetch(f"{self.image}/manifests/{tag}", json.load, index).get("manifests", []):
                notes = manifest["annotations"]
                if notes.get("sh.brew.bottle.digest") == self.digest:
                    return [{key: d.get(key) for key in ("full_name", "version", "compatibility_version")}
                            for d in json.loads(notes["sh.brew.tab"]).get("runtime_dependencies") or []]
        return []

    def native_code(self):
        return self.memory.fetch(f"{self.image}/blobs/sha256:{self.digest}", native_code, self.tag)


class Memory:
    """Results by bottle digest, which never change, kept in a file between runs."""

    def __init__(self, path):
        self.path = path
        self.before = json.loads(path.read_text()) if path and path.exists() else {}
        self.used = {}

    def get(self, key, compute):
        self.used[key] = self.before[key] if key in self.before else compute()
        return self.used[key]

    def fetch(self, url, read, *details):
        return self.get(f"{read.__name__} {url}", lambda: fetch(url, lambda response: read(response, *details)))

    def save(self):
        if self.path:
            self.path.parent.mkdir(parents=True, exist_ok=True)
            self.path.write_text(json.dumps(self.used))


def drift(tap, core, memory):
    """(bottles that cannot load a core library, candidates for a rebuild, number of private packages)."""
    names = {alias: entry["name"] for entry in core for alias in entry.get("aliases", []) + entry.get("oldnames", [])}
    core = {entry["name"]: entry for entry in core}

    read = []

    def major(version):
        return version.partition(".")[0]

    def current(name, tag):
        url = bottle_url(core[name], tag, other=False)
        return memory.fetch(url, core_libraries) if url else {"names": [], "versions": {}}

    def compare(name, bottle, code, dependencies):
        """(proofs that something is missing, libraries of the dependency that the bottle needs)."""
        libraries = current(name, bottle.tag)
        stems = {stem(library) for library in libraries["names"]}
        linked = set()
        for path in code["needs"]:
            library = path.rpartition("/")[2]
            owner = re.search(r"/opt/([^/]+)/", path)
            if names.get(owner[1], owner[1]) == name if owner else stem(library) in stems:
                linked.add(library)
        # Another version of the same formula, such as openssl@3 beside openssl@4, can provide the library.
        others = {names.get(d["full_name"], d["full_name"]) for d in dependencies} & set(core) - {name}
        provided = set(libraries["names"]).union(*(current(other, bottle.tag)["names"] for other in others
                                                   if other.partition("@")[0] == name.partition("@")[0]))
        proofs = [f"`{library}` is gone" for library in sorted(linked - provided)] if libraries["names"] else []
        for library, version in code["versions"]:
            defined = libraries["versions"].get(library)
            if library in linked and defined and version not in defined:
                proofs.append(f"`{library}` has no `{version}`")
        return proofs, [f"`{library}`" for library in sorted(linked)]

    def changed(path):
        text = path.read_text()
        formula = Formula(text)
        wanted = {names.get(name, name) for name, runtime in formula.depends.items() if runtime} & set(core)
        if not wanted or not re.search(r"^    root_url ", text, re.M):
            return []
        bottle, found = Bottle(path.stem, text, memory), []
        try:
            dependencies = bottle.built_with()
        except Private:
            return None
        read.append(path)
        for dependency in dependencies:
            name = names.get(dependency["full_name"], dependency["full_name"])
            if name not in wanted:
                continue
            now = core[name]["versions"]["stable"]
            before = dependency["compatibility_version"]
            # Core does not count a new Node.js ABI, and older bottles do not record the number.
            if name == "node" or before is None:
                differs = major(dependency["version"]) != major(now)
            else:
                differs = before != core[name].get("compatibility_version")
            if differs:
                found.append((name, dependency["version"], now))
        if not found:
            return []
        code, rows = bottle.native_code(), []
        for name, before, now in found:
            if name == "node":
                proofs, files = [], [f"`{addon}`" for addon in code["addons"]]
            else:
                proofs, files = compare(name, bottle, code, dependencies)
            if shown := (proofs or files)[:4]:
                rows.append((bool(proofs), (path.stem, before, f"{name} {now}", ", ".join(shown))))
        return rows

    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        results = list(pool.map(changed, sorted(tap.glob("Formula/**/*.rb"))))
    private = results.count(None)
    if private and not read:
        raise ConnectionError(f"the registry refused all {private} packages")
    rows = [row for rows in results for row in rows or []]
    return [row for broken, row in rows if broken], [row for broken, row in rows if not broken], private


def openspec_range(tap, core):
    """(whether openspecui accepts core's openspec, what to do), or None without such a formula."""
    formula = next(tap.glob("Formula/**/openspecui.rb"), None)
    if not formula:
        return None

    def numbers(version):
        if not re.fullmatch(r"\d+(\.\d+)*", version):
            raise LookupError(f"this check cannot order the version {version}")
        return [int(n) for n in version.split(".")]

    def accepted(version):
        source = fetch(OPENSPEC_RANGE.format(version), lambda response: response.read().decode())
        line = re.search(r"^export const OPENSPEC_CLI_ACCEPTED_RANGE = '(>=([\d.]+) <([\d.]+))'", source, re.M)
        if not line:
            raise LookupError(f"openspecui {version} has no OPENSPEC_CLI_ACCEPTED_RANGE that this check can read")
        return line[1], numbers(line[2]) <= numbers(current) < numbers(line[3])

    current = next((entry["versions"]["stable"] for entry in core if entry["name"] == "openspec"), None)
    packaged = re.search(r'^  url "\S+/openspecui%40([\d.]+)\.tar\.gz"', formula.read_text(), re.M)
    if not current or not packaged:
        raise LookupError("openspec is not in core, or the formula of openspecui has another URL")
    versions, fits = accepted(packaged[1])
    if fits:
        return True, f"openspecui {packaged[1]} accepts openspec {current} of core."
    try:
        latest = fetch(OPENSPECUI_LATEST, json.load)["version"]
        if numbers(latest) > numbers(packaged[1]) and accepted(latest)[1]:
            advice = f"openspecui {latest} accepts it: bump the formula."
        else:
            advice = f"The latest openspecui, {latest}, does not accept it either: wait for upstream."
    except (ConnectionError, Private, LookupError) as error:
        advice = f"The latest openspecui could not be checked: {error}"
    return False, f"openspecui {packaged[1]} accepts openspec `{versions}`, but core has {current}. {advice}"


def table(rows, columns=("formula", "has", "shared formula", "supports")):
    lines = [f"| {' | '.join(columns)} |", f"|{' --- |' * len(columns)}"]
    return "\n".join(lines + [f"| {' | '.join(row)} |" for row in sorted(rows)])


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("tap", nargs="?", type=pathlib.Path, default=pathlib.Path(__file__).resolve().parents[2])
    parser.add_argument("--core", default=CORE, help="the formula list of Homebrew/core")
    parser.add_argument("--cache", type=pathlib.Path, help="results of earlier runs, updated by this one")
    args = parser.parse_args()
    memory = Memory(args.cache)
    try:
        return compare_all(args, memory)
    finally:
        memory.save()


def compare_all(args, memory):
    try:
        core = fetch(args.core, json.load) if "://" in args.core else json.loads(pathlib.Path(args.core).read_text())
        found = report(args.tap, core, memory)
    except (ConnectionError, Private) as error:
        print(f"Could not compare the formulae: {error}")
        return 75
    print("## Python versions of shared formulae\n")
    if found[True]:
        print("These may not work for users now. Move the formula to a supported Python, or vendor the package, "
              f"and add a `revision`.\n\n{table(found[True])}\n")
    else:
        print("Every formula finds the packages that it shares.\n")
    if found[False]:
        print("The next build of these does not find a build tool. Vendor it as a resource with the next change; "
              f"it is harmless when the sdist does not need it.\n\n{table(found[False])}\n")
    unreadable = mismatch = False
    try:
        if result := openspec_range(args.tap, core):
            mismatch = not result[0]
            print(f"## openspecui and openspec\n\n{result[1]}\n")
    except (ConnectionError, Private, LookupError) as error:
        unreadable = True
        print(f"## openspecui and openspec\n\nCould not compare the versions: {error}\n")
    print("## Bottles and the libraries of core\n")
    try:
        broken, candidates, private = drift(args.tap, core, memory)
    except (ConnectionError, Private) as error:
        print(f"Could not compare the bottles: {error}")
        return 75
    columns = ("formula", "built with", "core has", "affected file")
    if broken:
        print("These cannot load a library that core replaced. Add a `revision`, and update a paired source, such as "
              f"pyarrow or torch, to the version that core has.\n\n{table(broken, columns)}\n")
    else:
        print("Every library that a bottle needs is still there.\n")
    if candidates:
        print("These may need a rebuild: a library changed its compatibility version, or Node.js its major version, "
              "since they were built. Check that the named file still loads, and add a `revision` if it does not.\n\n"
              f"{table(candidates, columns)}\n")
    if private:
        print(f"{private} formulae with a private package were not compared.")
    if unreadable:
        return 75
    return 3 if found[True] or broken or mismatch else 0


if __name__ == "__main__":
    sys.exit(main())
