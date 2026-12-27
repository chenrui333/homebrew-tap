#!/usr/bin/env python3
"""List formulae whose Python is no longer supported by a Homebrew/core formula that they share.

  shared-python-report.py [--core FILE_OR_URL] [TAP]

`depends_on "pydantic" => :no_linkage` shares core's package instead of vendoring it. When core drops an old
Python, the installed formula stops working although nothing in this tap changed. Core's dependency lists only
tell which formulae to look at (certifi, for example, lists one Python and ships its module for four), so the
answer comes from the file list of the current bottle. Bottles are streamed; nothing is unpacked or installed.

Exit status: 0 no formula is affected at run time, 3 at least one is, 75 core or a bottle was unreachable.
Python itself exits with 1 when this script crashes, so 1 never means a result.
"""
import argparse
import collections
import concurrent.futures
import json
import pathlib
import re
import sys
import tarfile
import time
import urllib.request

CORE = "https://formulae.brew.sh/api/formula.json"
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


def fetch(url, read):
    request = urllib.request.Request(url, headers={"User-Agent": "chenrui333/homebrew-tap"})
    if url.startswith("https://ghcr.io/"):
        request.add_unredirected_header("Authorization", "Bearer QQ==")  # anonymous access
    for delay in (2, 10, None):
        try:
            with urllib.request.urlopen(request, timeout=120) as response:
                return read(response)
        except (OSError, EOFError, ValueError, tarfile.TarError) as error:
            if delay is None:
                raise ConnectionError(f"{url}: {error}") from error
            time.sleep(delay)


def modules(response):
    """{(directory, Python version)} that a bottle has packages for."""
    found = set()
    with tarfile.open(fileobj=response, mode="r|gz") as bottle:
        for member in bottle:
            match = re.match(r"[^/]+/[^/]+/(lib|libexec/lib)/python(3\.\d+)/site-packages/.", member.name)
            if match:
                found.add((match[1].partition("/")[0], match[2]))
    return found


def pythons_in_core(entry):
    names = [d for key in ("dependencies", "build_dependencies", "test_dependencies") for d in entry.get(key, [])]
    return {n.partition("@")[2] for n in names if n.startswith("python@")}


def listing(versions):
    return ", ".join(sorted(versions, key=lambda v: [int(n) for n in v.split(".")]))


def report(tap, core):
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
        files = entry["bottle"].get("stable", {}).get("files", {})
        bottle = files.get("all") or files.get("x86_64_linux") or next(iter(files.values()), None)
        return fetch(bottle["url"], modules) if bottle else set()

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


def table(rows):
    lines = ["| formula | has | shared formula | supports |", "| --- | --- | --- | --- |"]
    return "\n".join(lines + [f"| {' | '.join(row)} |" for row in sorted(rows)])


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("tap", nargs="?", type=pathlib.Path, default=pathlib.Path(__file__).resolve().parents[2])
    parser.add_argument("--core", default=CORE, help="the formula list of Homebrew/core")
    args = parser.parse_args()
    try:
        core = fetch(args.core, json.load) if "://" in args.core else json.loads(pathlib.Path(args.core).read_text())
        found = report(args.tap, core)
    except ConnectionError as error:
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
              f"it is harmless when the sdist does not need it.\n\n{table(found[False])}")
    return 3 if found[True] else 0


if __name__ == "__main__":
    sys.exit(main())
