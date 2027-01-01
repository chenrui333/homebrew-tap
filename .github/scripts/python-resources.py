#!/usr/bin/env python3
"""Check and repair the vendored resources of a Python formula.

  python-resources.py check FORMULA.rb [--base OLD.rb]
  python-resources.py repair FORMULA.rb --base OLD.rb

Formulae install every sdist with `build_isolation: false` and without network access, so each build tool
has to be a resource (or a formula) that is installed first. `brew bump` rebuilds the resources from the
runtime dependencies alone: it drops tools that `extra_packages` does not list, and never adds the tools
that a newer sdist needs. `check` compares the formula with the metadata of its sdists. `repair` adds,
pins and orders the build tools after a bump, or changes nothing and says what a person has to do.

With --base, problems that the older formula already has are warnings, and only new ones fail.
Source archives are read in memory. Nothing is unpacked, imported or executed.

Exit status: 0 consistent or repaired, 1 needs a person, 75 PyPI or a source archive was unreachable.
"""
import argparse
import ast
import collections
import concurrent.futures
import configparser
import datetime
import email.parser
import functools
import http.client
import io
import json
import pathlib
import re
import sys
import tarfile
import time
import tomllib
import urllib.error
import urllib.request
import zipfile
import zlib

# pip ships the PEP 440 and PEP 508 parsers, so the Ubuntu runners need no extra package.
try:
    from packaging.requirements import InvalidRequirement, Requirement
    from packaging.specifiers import SpecifierSet
    from packaging.utils import canonicalize_name
    from packaging.version import InvalidVersion, Version
except ImportError:
    from pip._vendor.packaging.requirements import InvalidRequirement, Requirement
    from pip._vendor.packaging.specifiers import SpecifierSet
    from pip._vendor.packaging.utils import canonicalize_name
    from pip._vendor.packaging.version import InvalidVersion, Version

PYPI_FILES = "https://files.pythonhosted.org/"
PLATFORMS = {
    "macos": {"sys_platform": "darwin", "platform_system": "Darwin", "platform_machine": "arm64",
              "platform_release": "25.0.0"},
    "linux": {"sys_platform": "linux", "platform_system": "Linux", "platform_machine": "x86_64",
              "platform_release": "6.8.0"},
    "linux-arm": {"sys_platform": "linux", "platform_system": "Linux", "platform_machine": "aarch64",
                  "platform_release": "6.8.0"},
}
BUILD_FILES = ("pyproject.toml", "setup.py", "setup.cfg", "PKG-INFO")
MAX_BUILD_FILE = 2 * 2**20  # bytes; the largest real one is a few hundred kilobytes
MAX_ZIP = 200 * 2**20  # zip archives are held in memory, tar archives are streamed
# Programs that a backend asks for in get_requires_for_build_wheel instead of build-system.requires.
BACKEND_PROGRAMS = {"mesonpy": "ninja", "scikit_build_core": "cmake"}
# Formulae that provide a Python package under another name.
FORMULA_PACKAGES = {"python-setuptools": "setuptools", "python-packaging": "packaging", "pydantic": "pydantic-core"}
# Programs that no build imports, so the Python of their formula does not matter.
COMMANDS = {"cmake", "meson", "ninja", "swig"}
# Adding one of these is not enough: it, or what needs it, compiles code, which takes more formula changes.
COMPILED_TOOLS = {"cffi", "cmake", "cython", "maturin", "meson", "meson-python", "mypy", "nanobind", "ninja", "numpy",
                  "pybind11", "scikit-build-core", "setuptools-rust", "swig", "uv-build"}
# Old setup.py files request these for commands that no build runs.
TEST_COMMANDS = {"flake8", "nose", "pytest", "pytest-runner"}
SBOM_VARIABLE = "PYTHON_SBOM_DISABLE"
SBOM_LINES = ("    # platformdirs only attaches an SBOM when python-sbom is available; skip that optional step.\n"
              f'    ENV["{SBOM_VARIABLE}"] = "1"\n\n')
CYTHON_LINES = ("    # Cython is only needed at build time; skip compiling Cython itself\n"
                '    ENV["NO_CYTHON_COMPILE"] = "true"\n')
COOLDOWN = datetime.timedelta(days=1)  # brew ignores younger releases as well

Finding = collections.namedtuple("Finding", "kind package tool message")


class Unreachable(Exception):
    """PyPI or a source archive could not be read."""


class Unrepairable(Exception):
    """A person has to decide."""


class Missing(Unrepairable):
    """A source archive or a PyPI project does not exist."""


# --- Metadata -------------------------------------------------------------------------------------------

def build_files(stream, filename, directory="", backend=None):
    """The build files at the top of a source archive, or of one of its directories, as {name: text}.

    backend: the paths of a build backend in the archive. Its Python files are returned instead.
    """
    files = {}

    def wanted(path):
        path = path.removeprefix("./").partition("/")[2]
        if backend:
            return path if path.endswith(".py") and path.startswith(tuple(backend)) else None
        folder, _, name = path.rpartition("/")
        return name if folder == directory and name in BUILD_FILES else None

    def accept(size):
        if size > MAX_BUILD_FILE:
            raise Unrepairable(f"{filename} has a build file of {size} bytes, which is too large to be real")

    if filename.endswith((".zip", ".whl")):
        data = stream.read(MAX_ZIP + 1)
        if len(data) > MAX_ZIP:
            raise Unrepairable(f"{filename} is too large to read")
        archive = zipfile.ZipFile(io.BytesIO(data))
        for member in archive.infolist():
            if name := wanted(member.filename):
                accept(member.file_size)
                files[name] = archive.read(member).decode("utf-8", "replace")
        return files
    with tarfile.open(fileobj=stream, mode="r|*") as archive:
        for member in archive:
            if member.isfile() and (name := wanted(member.name)):
                accept(member.size)
                files[name] = archive.extractfile(member).read().decode("utf-8", "replace")
                if not backend and len(files) == len(BUILD_FILES):
                    break
    return files


def bottled_pythons(stream):
    """The Python versions for which a bottle has packages."""
    with tarfile.open(fileobj=stream, mode="r|gz") as bottle:
        path = re.compile(r"[^/]+/[^/]+/(?:libexec/)?lib/python(3\.\d+)/site-packages/.")
        return sorted({match[1] for member in bottle if (match := path.match(member.name))})


def literal_strings(node, tree):
    """The strings of a list, tuple or string literal, also through a module-level name."""
    if isinstance(node, ast.Name):
        values = [n.value for n in tree.body if isinstance(n, ast.Assign)
                  and any(isinstance(t, ast.Name) and t.id == node.id for t in n.targets)]
        node = values[-1] if values else None
    try:
        value = ast.literal_eval(node)
    except (ValueError, TypeError):
        return []
    return [value] if isinstance(value, str) else [v for v in value if isinstance(v, str)]


def backend_paths(files, directory=""):
    """Where a source keeps its own build backend, or nothing."""
    system = tomllib.loads(files.get("pyproject.toml", "")).get("build-system", {})
    module = system.get("build-backend", "").partition(":")[0].partition(".")[0]
    folders = [str(pathlib.PurePosixPath(directory, folder)) for folder in system.get("backend-path", []) if module]
    paths = [str(pathlib.PurePosixPath(folder, module)) for folder in folders]
    return [f"{path}{end}" for path in paths for end in ("/", ".py")]


def backend_requirements(files):
    """The Cython requirement that the backend in a source adds to those of build-system.requires.

    yarl, propcache and frozenlist do that in get_requires_for_build_wheel, which pip only calls for isolated builds.
    Other tools in such code depend on conditions, for example mpi4py in h5py and puccinialin in maturin.
    """
    found = []
    for text in files.values():
        if "def get_requires_for_build_wheel" not in text or "ython" not in text:
            continue
        for function in ast.walk(ast.parse(text)):
            if isinstance(function, ast.FunctionDef) and function.name == "get_requires_for_build_wheel":
                items = [item for node in ast.walk(function) if isinstance(node, ast.List) for item in node.elts]
                texts = [item.value for item in items if isinstance(item, ast.Constant) and isinstance(item.value, str)]
                found += [text for text in texts if re.match(r"cython\b", text, re.I)]
    return found


def poetry_requirement(name, value):
    """A Poetry dependency as PEP 508 text, for sources without PKG-INFO."""
    table = value if isinstance(value, dict) else {"version": value}
    text, specifiers = table.get("version", "*"), []
    for part in text.split(",") if isinstance(text, str) and "||" not in text else []:
        match = re.fullmatch(r"\s*(\^|~(?!=))?\s*(\d+(?:\.\d+)*)\s*", part)
        if not match:
            wildcard = re.fullmatch(r"\s*\d[\d.]*\.\*\s*", part)
            specifiers += [f"=={part.strip()}" if wildcard else part.strip()] if part.strip() != "*" else []
        elif not match[1]:
            specifiers.append(f"=={match[2]}")
        else:
            numbers = [int(n) for n in match[2].split(".")]
            # ^ allows changes after the first number that is not zero, ~ after the second number.
            fixed = next((i for i, n in enumerate(numbers) if n), len(numbers) - 1) if match[1] == "^" else \
                min(1, len(numbers) - 1)
            upper = [*numbers[:fixed], numbers[fixed] + 1]
            specifiers.append(f">={match[2]},<{'.'.join(map(str, upper))}")
    extras = f"[{','.join(table['extras'])}]" if table.get("extras") else ""
    markers = [f"({table['markers']})"] if table.get("markers") else []
    markers += [f'sys_platform == "{table["platform"]}"'] if table.get("platform") else []
    marker = f"; {' and '.join(markers)}" if markers else ""
    return f"{name}{extras}{','.join(specifiers)}{marker}"


def facts_from(files):
    """Build and runtime requirements that the build files declare. `dist` is None when they do not say."""
    project = tomllib.loads(files.get("pyproject.toml", ""))
    system = project.get("build-system", {})
    backend = system.get("build-backend", "setuptools.build_meta")
    requires = list(system.get("requires", ["setuptools"]))
    # Hatch build hooks declare their requirements outside build-system.requires.
    hatch = project.get("tool", {}).get("hatch", {}).get("build", {})
    for section in (hatch, hatch.get("targets", {}).get("wheel", {})):
        requires += section.get("dependencies", [])
        for hook in section.get("hooks", {}).values():
            if hook.get("enable-by-default", True):
                requires += hook.get("dependencies", [])
    imports = []
    if backend.startswith("setuptools") or ":setuptools" in backend:
        config = configparser.RawConfigParser(strict=False)
        try:
            config.read_string(files.get("setup.cfg", ""))
            listed = config.get("options", "setup_requires", fallback="").strip()
            requires += [r for r in (listed.splitlines() if "\n" in listed else listed.split(";")) if r.strip()]
        except configparser.Error:
            pass
        try:
            tree = ast.parse(files.get("setup.py", ""))
        except SyntaxError:
            tree = ast.Module(body=[], type_ignores=[])
        for node in ast.walk(tree):
            if isinstance(node, ast.Call):
                for keyword in node.keywords:
                    if keyword.arg == "setup_requires":
                        requires += literal_strings(keyword.value, tree)
        for node in tree.body:
            if isinstance(node, ast.Import):
                imports += [alias.name.partition(".")[0] for alias in node.names]
            elif isinstance(node, ast.ImportFrom) and node.module and not node.level:
                imports.append(node.module.partition(".")[0])

    dist = None
    if "PKG-INFO" in files:
        info = email.parser.HeaderParser().parsestr(files["PKG-INFO"])
        dist = info.get_all("Requires-Dist")
        unstated = {d.lower() for d in info.get_all("Dynamic") or []}
        if dist is None and "requires-dist" not in unstated and Version(info["Metadata-Version"]) >= Version("2.2"):
            dist = []
    elif "project" in project and "dependencies" not in project["project"].get("dynamic", []):
        dist = list(project["project"].get("dependencies", []))
        for extra, items in project["project"].get("optional-dependencies", {}).items():
            for item in items:
                requirement, _, marker = item.partition(";")
                dist.append(f'{requirement}; extra == "{extra}"' + (f" and ({marker.strip()})" if marker else ""))
    elif "poetry" in project.get("tool", {}):
        packages = project["tool"]["poetry"].get("dependencies", {})
        dist = [poetry_requirement(name, value) for name, value in packages.items()
                if name != "python" and not (isinstance(value, dict) and value.get("optional"))]
    return {"requires": list(dict.fromkeys(r.strip() for r in requires)), "backend": backend,
            "own_backend": "backend-path" in system, "imports": sorted(set(imports)), "dist": dist,
            "hatch_plugin": "hatch" in project.get("project", {}).get("entry-points", {}),
            "old_flit": "metadata" in project.get("tool", {}).get("flit", {})}


class Index:
    """PyPI and source archives, or the recorded copy of them that the tests use."""

    def __init__(self, recorded=None):
        self.recorded = recorded is not None
        self.data = recorded if self.recorded else {"facts": {}, "releases": {}, "dist": {}}
        self.now = datetime.datetime.fromisoformat(self.data["now"]) if "now" in self.data else \
            datetime.datetime.now(datetime.timezone.utc)

    def open(self, url, read, accept="*/*"):
        if self.recorded:
            raise KeyError(f"not recorded: {url}")
        request = urllib.request.Request(url, headers={"User-Agent": "chenrui333/homebrew-tap", "Accept": accept})
        if url.startswith("https://ghcr.io/"):
            request.add_unredirected_header("Authorization", "Bearer QQ==")  # anonymous access
        for delay in (2, 8, None):
            try:
                with urllib.request.urlopen(request, timeout=60) as response:
                    return read(response)
            except MemoryError as error:
                raise Unrepairable(f"{url} is too large to read") from error
            except (OSError, EOFError, tarfile.TarError, zipfile.BadZipFile, zlib.error, http.client.HTTPException,
                    json.JSONDecodeError, UnicodeDecodeError) as error:  # also cut off or replaced by an error page
                if isinstance(error, urllib.error.HTTPError) and error.code in (404, 410):
                    raise Missing(f"{url} does not exist any more") from error
                if delay is None:
                    raise Unreachable(f"{url}: {error}") from error
                time.sleep(delay)

    def facts(self, url, directory=""):
        key = f"{url}#{directory}" if directory else url
        if key not in self.data["facts"]:
            files = self.open(url, lambda response: build_files(response, url, directory))
            try:
                facts = facts_from(files) | {"empty": not files}
                if paths := backend_paths(files, directory):
                    code = self.open(url, lambda response: build_files(response, url, backend=paths))
                    facts["requires"] += [r for r in backend_requirements(code) if r not in facts["requires"]]
                self.data["facts"][key] = facts
            except (ValueError, SyntaxError, TypeError, AttributeError, RecursionError, MemoryError) as error:
                raise Unrepairable(f"{url} has unreadable build metadata: {error}") from error
        return self.data["facts"][key]

    def dist(self, name, version, url=None):
        """Runtime requirements: from the sdist if it states them, else from PyPI."""
        if url and not url.endswith(".whl") and self.facts(url)["dist"] is not None:
            return self.facts(url)["dist"]
        key = f"{name}=={version}"
        if key not in self.data["dist"]:
            info = self.open(f"https://pypi.org/pypi/{name}/{version}/json", json.load)["info"]
            self.data["dist"][key] = info["requires_dist"] or []
        return self.data["dist"][key]

    def shares(self, dependency, python):
        """Whether a build with this Python can import the package of a Homebrew/core formula.

        Core lists fewer Pythons than some bottles support, so the bottle decides when the list does not have it.
        """
        core, bottles = self.data.setdefault("core", {}), self.data.setdefault("bottles", {})
        if dependency not in core:
            try:
                entry = self.open(f"https://formulae.brew.sh/api/formula/{dependency}.json", json.load)
            except Missing:  # a formula of a tap, or an alias
                entry = {}
            names = entry.get("dependencies", []) + entry.get("build_dependencies", [])
            files = entry.get("bottle", {}).get("stable", {}).get("files", {})
            bottle = files.get("all") or files.get("x86_64_linux") or {}
            core[dependency] = {"pythons": sorted({n.partition("@")[2] for n in names if n.startswith("python@")}),
                                "bottle": bottle.get("url")}
        url = core[dependency]["bottle"]
        if not url or python in core[dependency]["pythons"]:
            return True
        if url not in bottles:
            bottles[url] = self.open(url, bottled_pythons)
        return not bottles[url] or python in bottles[url]

    def releases(self, name):
        """{version: {url, sha256, python, uploaded}} of the releases that brew could use."""
        if name not in self.data["releases"]:
            found = {}
            try:
                files = self.open(f"https://pypi.org/simple/{name}/", json.load,
                                  "application/vnd.pypi.simple.v1+json")["files"]
            except Missing:
                files = []
            for file in files:
                filename = file["filename"]
                sdist = filename.endswith((".tar.gz", ".zip"))
                version = split_filename(filename)[1] if sdist else filename.split("-")[1]
                if file.get("yanked") or not version:
                    continue
                entry = found.setdefault(version, {"url": None, "sha256": None, "uploaded": ""})
                entry["python"] = file.get("requires-python") or ""
                entry["uploaded"] = max(entry["uploaded"], file["upload-time"])
                usable = sdist or re.search(r"[.-]py3[^-]*-none-any\.whl$", filename)
                if usable and (sdist or not entry["url"]):
                    entry |= {"url": file["url"], "sha256": file["hashes"]["sha256"]}
            self.data["releases"][name] = {v: e for v, e in found.items() if e["url"]}
        return self.data["releases"][name]

    def newest(self, name, specifiers, python):
        """The newest release that every specifier and the formula's Python accept, as (version, entry)."""
        best = None
        for text, entry in self.releases(name).items():
            try:
                version = Version(text)
            except InvalidVersion:
                continue
            uploaded = datetime.datetime.fromisoformat(entry["uploaded"].replace("Z", "+00:00"))
            if version.is_prerelease or self.now - uploaded < COOLDOWN or \
                    not SpecifierSet(entry["python"]).contains(f"{python}.5") or \
                    not all(s.contains(version) for s in specifiers):
                continue
            if best is None or version > best[0]:
                best = (version, text, entry)
        return best and best[1:]


# --- Formula --------------------------------------------------------------------------------------------

def split_filename(filename):
    """(name, version) of a source archive."""
    match = re.match(r"(.*)-v?(\d[\w.!+]*?)(?:\.tar\.\w+|\.tgz|\.zip|-py[23].*\.whl)$", filename)
    return (canonicalize_name(match[1]), match[2]) if match else (None, None)


def resource_blocks(text):
    """(label, body, start, end) of every resource block, also when brew indented its end wrongly."""
    position, found = 0, []
    while match := re.compile(r'^ *resource "([^"]+)" do\n', re.M).search(text, position):
        depth = 1
        for line in re.compile(r"^.*\n", re.M).finditer(text, match.end()):
            if re.search(r"^(?! *#)(?: *(?:if|unless|case|begin)\b|.*\bdo(?: \|[^|]*\|)?$)", line[0]):
                depth += 1
            elif re.fullmatch(r" *end\n", line[0]):
                depth -= 1
            if depth == 0:
                break
        position = line.end() if depth == 0 else match.end()
        found.append((match[1], text[match.end():position], match.start(), position))
    return found


class Resource:
    def __init__(self, label, body, platform, start, end, scoped=False):
        self.label, self.platform, self.start, self.end = label, platform, start, end
        self.scoped = scoped  # in an `on_linux` or similar block
        url = re.search(r'^ +url "([^"]+)"', body, re.M)
        self.url = url[1] if url else ""
        self.pypi = self.url.startswith(PYPI_FILES)
        self.kept = bool(re.search(r"^ +livecheck do", body, re.M))
        self.patched = bool(re.search(r"^ +patch ", body, re.M))
        name, version = split_filename(self.url.rpartition("/")[2])
        explicit = re.search(r'^ +version "([^"]+)"', body, re.M)
        alias = re.search(r'^ +self\.name = "([^"]+)"', body, re.M)
        if not self.pypi:
            name = canonicalize_name(alias[1]) if alias else \
                re.sub(r"^(?:homebrew|build)-|(?:-\d+)+$", "", canonicalize_name(label))
            tag = re.search(r"/(?:refs/tags/|archive/|download/)[^/]*?v?(\d[\w.]*?)(?:\.tar\.gz|\.zip|/|$)", self.url)
            version = tag and tag[1]
        self.name, self.version = name or canonicalize_name(label), explicit[1] if explicit else version
        self.readable = self.url.endswith((".tar.gz", ".zip", ".tgz", ".tar.bz2", ".tar.xz"))

    def on(self, platform):
        return self.platform is None or platform.startswith(self.platform)


def words(text):
    """The strings of a Ruby `%w[]`, array or string literal; `%w[]` may contain `name[extra]`."""
    text = text.strip()
    if text.startswith("%w["):
        depth, end = 1, 3
        while depth and end < len(text):
            depth += {"[": 1, "]": -1}.get(text[end], 0)
            end += 1
        return text[3:end - 1].split()
    if text.startswith("["):
        return re.findall(r'"([^"]*)"', text.partition("]")[0])
    return re.findall(r'^"([^"]*)"', text)


class Unusual(Exception):
    """The formula does something with its resources that this file does not follow."""


class Formula:
    def __init__(self, text):
        self.text = text
        test = re.search(r"^  test do\n.*?^  end$", text, re.M | re.S)
        platforms = [(m.start(), m.end(), m[2]) for m in
                     re.finditer(r"^( *)on_(\w+)\b[^\n]* do\n.*?^\1end$", text, re.M | re.S)]
        blocks = resource_blocks(text)
        self.resources = []
        for label, body, start, end in blocks:
            if test and test.start() < start < test.end():
                continue
            around = [p for first, last, p in platforms if first < start < last]
            platform = next((p for p in around if p in ("macos", "linux")), None)
            self.resources.append(Resource(label, body, platform, start, end, bool(around)))
        self.labels = {r.label: r for r in self.resources}
        ends = [0, *(end for *_, end in blocks)]
        code = "".join(text[end:start] for end, start in zip(ends, [*(start for *_, start, _ in blocks), len(text)]))
        self.code = re.sub(r"^ *#.*\n", "", code, flags=re.M)
        self.depends = set(re.findall(r'^ +(?:depends_on|uses_from_macos) "([^"]+)"', text, re.M))
        self.brewed = {}  # {Python package: the formula that provides it}
        for name in sorted(self.depends):
            for package in {name, FORMULA_PACKAGES.get(name, name)}:
                self.brewed[canonicalize_name(package.partition("@")[0])] = name
        created = re.search(r'virtualenv_create\(.*?"python@?(3\.\d+)"', self.code)
        versions = [created[1]] if created else re.findall(r'"python@(3\.\d+)"', text)
        self.python = max(versions, key=Version, default="3.15")
        # Homebrew's Python brings wheel along up to 3.14, and virtual environments can import it.
        if Version(self.python) < Version("3.15") and "system_site_packages: false" not in self.code:
            self.brewed["wheel"] = None
        source = [re.search(rf'^  (?:  )?{key} "[^"]+"', self.code, re.M) for key in ("url", "version")]
        self.main = Resource("(main)", "\n".join(m[0] for m in source if m), None, 0, 0)
        tag = re.search(r'^  url "(https://github\.com/[^"]+)\.git",\s+tag: +"([^"]+)"', self.code, re.M)
        if tag:  # GitHub has the same files as an archive
            self.main.url, self.main.readable = f"{tag[1]}/archive/refs/tags/{tag[2]}.tar.gz", True
        self.pypi_packages()
        self.follow_install()
        # pip fetches the build tools of an isolated build by itself.
        self.isolated_builds = "build_isolation: false" not in self.code

    def pypi_packages(self):
        """Read the `pypi_packages` line: the main package, extra_packages and exclude_packages."""
        match = re.search(r"^  pypi_packages (.*?)\n(?=\n|  [a-z])", self.text, re.M | re.S)
        self.packages_span = match and match.span()
        block = match[1] if match else ""
        self.lists = {}
        keys = ("package_name", "exclude_packages", "extra_packages")
        for key in sorted(keys, key=lambda k: block.find(f"{k}:")):  # as written
            value = re.search(key + r": +(.*)", block, re.S)
            self.lists[key] = words(value[1]) if value else []
        self.package_name = self.lists["package_name"][0] if re.search(r"package_name: +\"", block) else None
        # Without this line brew only refreshes the resources of a formula whose main source is on PyPI.
        self.refreshed = bool(match) or self.main.pypi

    def blockers(self, kept=None):
        """Why `brew bump` stops with an error instead of updating the resources.

        kept: the packages that brew resolves. It accepts another source for those, and only for those.
        """
        found = []
        if not self.refreshed:
            return found
        updated = [r for r in self.resources if not r.kept]
        if foreign := [r.label for r in updated if not r.pypi and r.label not in (kept or ())]:
            found.append(f"non-PyPI resources: {', '.join(foreign)}")
        top = [r for r in updated if re.match("  r", self.text[r.start:])]
        if any(re.sub(r"\s", "", self.text[a.end:b.start]) for a, b in zip(top, top[1:])):
            found.append("resource blocks are not contiguous")
        return found

    # A small reader for the usual shapes of `def install`: word lists, `.each`, `resource(x)`, `.stage` and
    # `resources.reject`. Everything else that touches resources raises Unusual, and order is not checked.
    def follow_install(self):
        self.references, self.installs, self.edited, self.isolated = [], [], set(), set()
        self.ordered, self.main_directory = True, ""
        for method in ("fetch", "install"):
            body = re.search(rf"^  def {method}\n(.*?)^  end$", self.code, re.M | re.S)
            self.variables = {}
            try:
                self.follow(self.logical_lines(body[1]) if body else [], None)
            except Unusual:
                self.ordered = self.ordered and method != "install"
        if not self.ordered:
            self.installs = []
            for value in re.findall(r"\bbuild_resources = (%w\[.*?\])", self.code, re.S):
                self.references += words(value)
            self.references += re.findall(r'\bresource\("([^"]+)"\)', self.code)
        self.references = [n for n in dict.fromkeys(self.references) if "#{" not in n]
        listed = re.findall(r"^    build_resources = (%w\[.*?\])", self.code, re.S | re.M)
        self.build_list = words(listed[0]) if len(listed) == 1 else []

    @staticmethod
    def logical_lines(body):
        body = re.sub(r"%w\[[^\]]*\]", lambda m: " ".join(m[0].split()), body)
        body = re.sub(r"(,|\|\||&&|[\[{(]|\{ \|\w+\|| [+-])\n\s*", r"\1 ", body)
        body = re.sub(r"\n\s*([\]})]|\.\w)", r" \1", body)
        return [(len(line) - len(line.lstrip()), line.strip()) for line in body.splitlines() if line.strip()]

    def names(self, text):
        """Evaluate an expression that yields resource names."""
        text = re.sub(r"\.map \{ \|\w+\| resource\(\w+\) \}$", "", text.strip())
        if text.startswith("resources"):
            return self.remaining(text)
        result, subtract, rest = [], False, text
        while rest:
            token = re.match(r'\s*(?:(%w\[.*?\])|"([^"]*)"|\*?([a-z_]\w*)(?:\.keys)?|([+-])|[\[\](),]|\s)\s*', rest)
            if not token:
                raise Unusual(text)
            rest = rest[token.end():]
            if token[4]:
                subtract = token[4] == "-"
                continue
            found = words(token[1]) if token[1] else [token[2]] if token[2] else \
                self.variables.get(token[3]) if token[3] else []
            if found is None:
                raise Unusual(text)
            result = [n for n in result if n not in found] if subtract else result + found
        return result

    def remaining(self, text):
        labels = [r.label for r in self.resources]
        if text == "resources":
            return labels
        if text.startswith("resources - "):
            excluded = self.names(text.removeprefix("resources - "))
            return [n for n in labels if n not in excluded]
        match = re.fullmatch(r"resources\.reject \{ \|(\w+)\| (.*) \}", text)
        if not match:
            raise Unusual(text)
        excluded = []
        for term in match[2].split("||"):
            name = re.escape(match[1]) + r"\.name"
            if found := re.fullmatch(rf'\s*{name} == "([^"]+)"\s*', term):
                excluded.append(found[1])
            elif found := re.fullmatch(rf"\s*(.*)\.include\?(?:\({name}\)| {name})\s*", term):
                excluded += self.names(found[1])
            else:
                raise Unusual(text)
        return [n for n in labels if n not in excluded]

    def install(self, expression, staged):
        isolated = "build_isolation: false" not in expression
        target = re.sub(r",\s*(?:build_isolation|link_manpages):.*", "", expression).strip("() ")
        if re.match(r'buildpath|"\."', target) or (staged is None and target.startswith("Pathname.pwd")):
            directory = re.fullmatch(r'buildpath/"([^"]+)"', target)
            self.main_directory = directory[1] if directory else self.main_directory
            found = [self.main.label]
        elif staged and re.match(r'Pathname\.pwd|"\."', target):
            found = [staged]
        elif match := re.fullmatch(r"resource[( ]([^()]+)", target):
            found = self.names(match[1])
        elif re.match(r"%w|\[|resources|\w+$", target):
            found = self.names(target)
        else:
            raise Unusual(expression)
        self.installs += found
        self.references += [n for n in found if n != self.main.label]
        if isolated:
            self.isolated.update(found)

    def follow(self, lines, staged):
        index = 0
        while index < len(lines):
            indent, line = lines[index]
            end = index + 1
            while end < len(lines) and lines[end][0] > indent:
                end += 1
            body = lines[index + 1:end]
            index = end
            if match := re.fullmatch(r"(.+)\.each (?:do|\{) \|(\w+)(?:, \w+)?\|(?: (.*) \})?", line):
                for name in self.names(match[1]):
                    self.variables[match[2]] = [name]
                    self.follow([(indent + 2, match[3])] if match[3] else body, staged)
                self.variables.pop(match[2], None)
            elif (match := re.fullmatch(r"(?:resource\(([^()]+)\)|(\w+))\.stage (?:do|\{ (.*) \})", line)) and \
                    (match[1] or match[2] in self.variables):
                found = self.names(match[1] or match[2])
                self.references += found
                inner = [(indent + 2, match[3])] if match[3] else body
                if any(not re.search(r'pip_install|^end$|^cd "|"cargo"', text) for _, text in inner):
                    self.edited.update(found)
                self.follow(inner, found[0])
            elif match := re.search(r"\bpip_install(?:_and_link)?(?: |\()(.*)", line):
                self.install(match[1], staged)
            elif match := re.fullmatch(r"(\w+) = (.*)", line):
                if re.fullmatch(r'\{ *(?:"[^"]*" => "[^"]*",? *)+\}', match[2]):  # { resource => directory }
                    self.variables[match[1]] = re.findall(r'"([^"]*)" =>', match[2])
                elif re.match(r"%w|\[|resources\b|\w+ [+-] ", match[2]):
                    try:
                        self.variables[match[1]] = self.names(match[2])
                    except Unusual:
                        self.variables.pop(match[1], None)
            elif re.search(r'"pip"', line) and staged:
                self.installs.append(staged)
                self.isolated.add(staged)
            elif re.match(r"next\b", line) and self.variables:  # skips some of the resources
                raise Unusual(line)
            elif re.search(r"\bresources?\b(?!_|/|\.name\b)", line) and not re.search(r"^def |inreplace", line):
                raise Unusual(line)
            elif body:
                self.follow(body, staged)


def minimum(requirement):
    """The specifiers of a requirement without its upper bounds."""
    lower = [re.sub("^(?:~=|===?)", ">=", str(s)).removesuffix(".*") for s in requirement.specifier
             if s.operator in (">", ">=", "~=", "==", "===")]
    return SpecifierSet(",".join(lower))


# --- Check ----------------------------------------------------------------------------------------------

class Checker:
    def __init__(self, formula, index):
        self.formula, self.index, self.notes = formula, index, []
        self.by_name = collections.defaultdict(list)
        for resource in formula.resources:
            self.by_name[resource.name].append(resource)
        self.tools = {formula.labels[n].name for n in formula.build_list if n in formula.labels}
        self.enforced = {}  # {(owner, text): the specifiers without which a build fails}
        self.wanted = collections.defaultdict(dict)  # build requirements: {tool: {(owner, text): requirement}}
        # A source that `install` edits may no longer need what its metadata says.
        self.edits = re.findall(r'(?:inreplace|gsub!|sub!).*(?:\n +["\'].*)*', formula.code)

    def load(self):
        """Read every archive once, in parallel."""
        sources = [(r.url, "") for r in self.formula.resources if r.readable]
        if self.formula.main.readable:
            sources.append((self.formula.main.url, self.formula.main_directory))
        with concurrent.futures.ThreadPoolExecutor(8) as pool:
            list(pool.map(lambda source: self.index.facts(*source), sources))

    def facts(self, resource):
        if not resource.readable:
            return None
        found = self.index.facts(resource.url, self.formula.main_directory if resource is self.formula.main else "")
        return None if found["empty"] else found

    def applies(self, requirement, platform, extras=()):
        if requirement.marker is None:
            return True
        python = self.formula.python
        environment = {"python_version": python, "python_full_version": f"{python}.5", "os_name": "posix",
                       "implementation_name": "cpython", "platform_python_implementation": "CPython",
                       "implementation_version": f"{python}.5", "platform_version": "0"}
        for extra in ["", *extras]:
            try:
                if requirement.marker.evaluate(environment | PLATFORMS[platform] | {"extra": extra}):
                    return True
            except InvalidVersion:  # an extra named like a version, compared with no extra
                pass
        return False

    def parse(self, items, platform, extras=()):
        for item in items:
            try:
                requirement = Requirement(item)
            except InvalidRequirement:
                self.notes.append(f"unreadable requirement {item!r}")
                continue
            if self.applies(requirement, platform, extras):
                yield canonicalize_name(requirement.name), requirement

    def shared(self, tool):
        """Whether a formula provides this tool to the builds."""
        dependency = self.formula.brewed.get(tool)
        return tool in self.formula.brewed and (dependency is None or "/" in dependency or tool in COMMANDS or
                                                self.index.shares(dependency, self.formula.python))

    def rewritten(self, resource, tool):
        """Whether `install` edits this source and names the tool in the edit."""
        edited = resource.label in self.formula.edited or resource.patched or resource is self.formula.main or \
            not self.formula.ordered
        return edited and any(re.search(tool.replace("-", "[-_.]"), edit) for edit in self.edits)

    def build_requirements(self, resource, platform):
        """(tool, requirement) pairs that building this resource needs."""
        facts = self.facts(resource)
        if facts is None:
            return
        for tool, requirement in self.parse(facts["requires"], platform):
            if tool == resource.name:
                continue
            if self.rewritten(resource, tool):
                if tool == "uv-build" and "hatchling" in " ".join(self.edits):
                    yield "hatchling", Requirement("hatchling")
                continue
            # setuptools 70.1 and newer build wheels without the wheel package.
            if tool in TEST_COMMANDS or (tool == "wheel" and "wheel" not in facts["imports"]):
                continue
            yield tool, requirement
        module = facts["backend"].partition(".")[0].partition(":")[0]
        if program := BACKEND_PROGRAMS.get(module):
            yield program, Requirement(program)

    @functools.cache
    def runtime(self, name, version, url, extras, platform):
        return list(self.parse(self.index.dist(name, version, url), platform, extras))

    def runtime_requirements(self, resource, extras, platform):
        if resource.pypi:
            return self.runtime(resource.name, resource.version, resource.url, tuple(sorted(extras)), platform)
        facts = self.facts(resource)
        return list(self.parse(facts["dist"] or [], platform, extras)) if facts else []

    def main_requirements(self, platform):
        """Runtime requirements of the main source, or None if neither it nor PyPI states them."""
        formula, main = self.formula, self.formula.main
        facts = self.facts(main)
        dist = facts and facts["dist"]
        if dist is None and main.pypi:
            dist = self.index.dist(main.name, main.version)
        extras = Requirement(formula.package_name).extras if formula.package_name else ()
        return None if dist is None else list(self.parse(dist, platform, extras))

    def runtime_bounds(self):
        """What the program and its packages need at run time: {name: {(owner, text): requirement}}."""
        bounds = collections.defaultdict(dict)
        for platform in PLATFORMS:
            pending = [(self.formula.main, *found) for found in self.main_requirements(platform) or []]
            for resource in self.formula.resources:
                pending += [(resource, *found) for found in self.runtime_requirements(resource, (), platform)]
            for entry in self.formula.lists["extra_packages"]:  # only for its extras: a repair may move its pin
                requirement = Requirement(entry)
                pending.append((None, canonicalize_name(requirement.name), requirement))
            seen = set()
            while pending:
                owner, name, requirement = pending.pop()
                if owner:
                    bounds[name][owner.name, str(requirement)] = requirement
                extras = tuple(sorted(requirement.extras))
                if extras and (name, extras) not in seen:
                    seen.add((name, extras))
                    for resource in self.by_name[name]:
                        pending += [(resource, *found)
                                    for found in self.runtime_requirements(resource, extras, platform)]
        return bounds

    def used_by_program(self, tool):
        """Whether the program itself needs this package at run time, or may need it."""
        for platform in PLATFORMS:
            pending, seen = self.main_requirements(platform), set()
            if pending is None:
                return True
            while pending:
                name, requirement = pending.pop()
                if name == tool:
                    return True
                if (key := (name, tuple(sorted(requirement.extras)))) not in seen:
                    seen.add(key)
                    for resource in self.by_name[name]:
                        pending += self.runtime_requirements(resource, requirement.extras, platform)
        return False

    def closure(self, tool, requirement, platform):
        """The tool and what it imports: (owner or None, name, requirement)."""
        pending, seen = [(None, tool, requirement)], {}
        while pending:
            owner, name, wanted = pending.pop(0)
            if (name, str(wanted)) in seen:
                continue
            seen[name, str(wanted)] = (owner, name, wanted)
            for resource in self.by_name[name][:1]:
                pending += [(resource, n, r) for n, r in self.runtime_requirements(resource, wanted.extras, platform)]
        return list(seen.values())

    def everything(self):
        return [*self.formula.resources, self.formula.main]

    def needs(self, resource, platform):
        """All tools that have to be installed before this resource: (owner, tool, requirement)."""
        found = []
        for tool, requirement in self.build_requirements(resource, platform):
            found += [(owner or resource, name, wanted) for owner, name, wanted in
                      self.closure(tool, requirement, platform) if name != resource.name]
        facts = self.facts(resource)
        if facts and facts["own_backend"] and resource.name in self.tools:  # it imports its own requirements
            for name, wanted in self.runtime_requirements(resource, (), platform):
                found += [(owner or resource, n, w) for owner, n, w in self.closure(name, wanted, platform)
                          if n != resource.name]
        return found

    def hatch_plugin(self, name):
        return any((self.facts(r) or {}).get("hatch_plugin") for r in self.by_name[name])

    def loaded_plugins(self, resource, needed, installed, platform):
        """What the other Hatch plugins import. hatchling loads all of them as soon as a package names one."""
        if not any(self.hatch_plugin(tool) for _, tool, _ in needed):
            return []
        found = []
        for name in sorted(filter(self.hatch_plugin, installed)):
            closure = self.closure(name, Requirement(name), platform)
            found += [(owner, tool, Requirement(tool)) for owner, tool, _ in closure if owner and tool != resource.name]
        known = {tool for _, tool, _ in needed}
        return [item for item in found if item[1] not in known]  # nothing compares versions on import

    def findings(self):
        formula, found = self.formula, {}

        def add(kind, package, tool, message):
            found.setdefault((kind, package, tool), Finding(kind, package, tool, message))

        for resource in formula.resources:
            if not resource.scoped and sum(r.label == resource.label for r in formula.resources) > 1:
                add("duplicate", resource.label, resource.label,
                    f"resource \"{resource.label}\" is defined more than once")
        for label in formula.references:
            if label not in formula.labels:
                add("no-stanza", label, label, f"install uses resource \"{label}\", which has no resource block")
        for platform in PLATFORMS if not formula.isolated_builds else ():
            self.check_platform(platform, add)
        for resource in self.everything():
            facts = self.facts(resource)
            if facts is None:
                if not resource.url.endswith(".whl"):
                    self.notes.append(f"{resource.label}: no build metadata in {resource.url or 'its source'}")
            elif facts["backend"].startswith("python_sbom_backend") and SBOM_VARIABLE not in formula.code:
                add("environment", resource.name, SBOM_VARIABLE,
                    f"{resource.name} {resource.version} is built with python-sbom-backend: set "
                    f"ENV[\"{SBOM_VARIABLE}\"] = \"1\", or it asks for python-sbom")
        for entry in formula.lists["extra_packages"]:
            # brew reads everything before `==` as the name, where it turns dots into hyphens.
            if re.search(r"[<>~!]=?[^=]*[._]", entry):
                add("range", entry, entry, f"brew passes the extra_packages entry {entry} to pip as "
                                           f"{re.sub('[-_.]+', '-', entry)}: use `==` or a bound without dots")
        if not formula.refreshed:
            self.check_runtime(add)
        kept = self.kept_by_bump() if formula.refreshed else None
        self.notes += [f"`brew bump` stops with an error: {blocker}" for blocker in formula.blockers(kept)]
        if replaced := [r.label for r in formula.resources if not r.pypi and not r.kept and r.label in (kept or ())]:
            self.notes.append(f"`brew bump` replaces the source of {listing(replaced)} by the archive on PyPI at the "
                              "next release")
        for tool in self.unlisted():
            add("not-listed", tool, tool, f"{tool} is only needed to build, so the next `brew bump` drops it: "
                                          "add it to `pypi_packages extra_packages:`")
        if not formula.ordered:
            self.notes.append("install is not a plain list of resources, so the order was not checked")
        return list(found.values())

    def check_runtime(self, add):
        """Compare what the program needs at run time with the resources of a formula that brew does not refresh.

        brew resolves the others itself, and leaves out what comes with a shared formula or what install adds.
        """
        formula, main = self.formula, self.formula.main
        for platform in PLATFORMS:
            requirements = self.main_requirements(platform)
            if requirements is None:
                self.notes.append("`brew bump` does not refresh the resources, and the main source does not state its "
                                  "runtime dependencies, so they were not checked")
                return
            for name, requirement in requirements:
                have = [r.version for r in self.by_name[name] if r.on(platform)]
                if name in formula.brewed or self.rewritten(main, name) or \
                        any(v is None or requirement.specifier.contains(v, prereleases=True) for v in have):
                    continue
                state = f"but the resource is {name} {', '.join(have)}" if have else \
                    "and there is no resource or formula for it"
                add("runtime", main.name, name,
                    f"the main source needs {requirement} at run time, {state}: `brew bump` does not refresh the "
                    "resources of this formula, so update them by hand")

    def check_platform(self, platform, add):
        formula = self.formula
        order = formula.installs if formula.ordered else []
        done, versions = set(), collections.defaultdict(list)
        available = collections.defaultdict(list)
        for resource in formula.resources:
            if resource.on(platform):
                available[resource.name].append(resource)
        sequence = [formula.labels.get(n) or (formula.main if n == formula.main.label else None) for n in order] or \
            self.everything()
        for resource in sequence:
            if resource is None or not resource.on(platform):
                continue
            if resource.label not in formula.isolated:
                needed = self.needs(resource, platform)
                loaded = self.loaded_plugins(resource, needed, done, platform)
                for owner, tool, requirement in needed + loaded:
                    self.tools.add(tool)
                    key = owner.name, str(requirement)
                    self.wanted[tool][key] = requirement
                    self.enforced[key] = enforced = minimum(requirement)
                    if tool == "flit-core" and (self.facts(owner) or {}).get("old_flit"):
                        self.enforced[key] = enforced = enforced & SpecifierSet("<4")  # 4 rejects [tool.flit.metadata]
                    if self.shared(tool):
                        continue
                    label = f"{owner.name} {owner.version}" if owner is not formula.main else "the main source"
                    if not available[tool] and tool in formula.brewed:
                        add("python", owner.name, tool,
                            f"{label} needs {requirement} to build, and the {formula.brewed[tool]} formula does not "
                            f"have it for Python {formula.python}: add it as a resource")
                    elif not available[tool]:
                        add("missing", owner.name, tool, f"{label} needs {requirement} to build, and there is no "
                                                         f"resource or formula for it")
                    elif formula.ordered and tool not in done:
                        if (owner.name, tool) == ("hatchling", "tomlkit"):  # only for `hatchling version`
                            continue
                        add("order", resource.name, tool,
                            f"{tool} has to be installed before {resource.name}" +
                            (f", because hatchling loads all plugins and one needs {owner.name}"
                             if (owner, tool, requirement) in loaded else ""))
                    else:
                        have = versions[tool][-1:] if formula.ordered else [r.version for r in available[tool]]
                        accepted = requirement.specifier & enforced
                        if not any(v is None or accepted.contains(v, prereleases=True) for v in have):
                            recent = any(enforced.contains(v, prereleases=True) for v in have)
                            add("cap" if recent else "version", owner.name, tool,
                                f"{label} needs {requirement} to build, but the resource is {tool} {', '.join(have)}")
            done.add(resource.name)
            versions[resource.name].append(resource.version)

    def reachable(self, requirements, platform):
        """Names in the dependency tree of some requirements; PyPI answers for packages that are no resource."""
        pending, seen = list(requirements), set()
        while pending:
            name, requirement = pending.pop()
            extras = tuple(sorted(requirement.extras))
            if (name, extras) in seen:
                continue
            seen.add((name, extras))
            resource = next((r for r in self.by_name[name] if r.pypi and not r.kept), None)
            if resource:
                pending += self.runtime(name, resource.version, resource.url, extras, platform)
            elif release := self.index.newest(name, [requirement.specifier], self.formula.python):
                pending += self.runtime(name, release[0], None, extras, platform)
        return {name for name, _ in seen}

    def kept_by_bump(self):
        """The packages for which brew writes a resource, or None when the main source does not say."""
        formula = self.formula
        listed = [Requirement(entry) for entry in formula.lists["extra_packages"]]
        listed = [(canonicalize_name(requirement.name), requirement) for requirement in listed]
        kept = set()
        for platform in PLATFORMS:
            roots = [] if formula.package_name == "" else self.main_requirements(platform)
            if roots is None:
                return None
            found = self.reachable([*roots, *listed], platform)
            excluded = [Requirement(name) for name in formula.lists["exclude_packages"]]
            excluded = [(canonicalize_name(e.name), e) for e in excluded if canonicalize_name(e.name) in found]
            kept |= found - (self.reachable(excluded, platform) - {name for name, _ in listed})
        return kept

    def unlisted(self):
        """Build tools that the next bump would drop."""
        if not self.formula.refreshed:
            return []
        kept = self.kept_by_bump()
        if kept is None:
            self.notes.append("the main source does not state its runtime dependencies, so extra_packages was not "
                              "checked")
            return []
        return sorted({r.name for r in self.formula.resources
                       if r.pypi and not r.kept and r.name in self.tools and r.name not in kept})


# --- Repair ---------------------------------------------------------------------------------------------

def inspect(text, index):
    checker = Checker(Formula(text), index)
    checker.load()
    return checker, checker.findings()


def new_findings(findings, base):
    known = {(f.kind, f.package, f.tool) for f in base}
    return [f for f in findings if (f.kind, f.package, f.tool) not in known]


def listing(items):
    return items[0] if len(items) == 1 else f"{', '.join(items[:-1])} and {items[-1]}"


def word_array(items, indent, width):
    """`%w[]` on one line if it fits, else wrapped like the other formulae."""
    if width + len(" ".join(items)) < 110:
        return f'"{items[0]}"' if len(items) == 1 else f"%w[{' '.join(items)}]"
    lines, line = [], ""
    for item in items:
        if line and indent + 2 + len(line) + 1 + len(item) > 110:
            lines.append(line)
            line = ""
        line = f"{line} {item}".strip()
    return "%w[\n" + "".join(f"{' ' * (indent + 2)}{line}\n" for line in [*lines, line]) + " " * indent + "]"


class Repair:
    def __init__(self, text, base, index):
        self.index = index
        self.reset(text)
        self.base = Formula(base)
        self.base_checker, self.base_findings = inspect(base, index)

    def reset(self, text):
        self.text, self.actions, self.chosen = text, [], {}
        self.added, self.vendored, self.removed = set(), set(), set()

    def run(self):
        moved = self.platform_blocks()
        try:
            return self.vendor_and_repair()
        finally:
            self.actions = moved + self.actions

    def vendor_and_repair(self):
        text = self.text
        if self.vendor():
            try:
                return self.repair()
            except Unrepairable as error:  # the previous version has the same problem, so go on without that change
                kept = [f"kept the formula for {tool}, although it lacks this Python: {reason}"
                        for tool in sorted(self.vendored) for reason in str(error).splitlines()]
                self.reset(text)
                self.actions += kept
        return self.repair()

    def platform_blocks(self):
        """Undo the copies that brew makes of resources in platform blocks. Returns what was done.

        brew runs on Linux, resolves the resources of `on_linux` as well, and writes all that it resolved to the main
        list, without looking at the platform blocks. An unchanged resource even keeps the indentation of its block.
        """
        actions = []
        for label in sorted({r.label for r in self.base.resources if r.scoped}):
            checker = Checker(Formula(self.text), self.index)
            found = [r for r in checker.formula.resources if r.label == label]
            copies, blocks = [r for r in found if not r.scoped], [r for r in found if r.scoped]
            if len(copies) != 1 or not blocks or any(r.label == label and not r.scoped for r in self.base.resources):
                continue
            copy, block = copies[0], blocks[0]
            others = [p for p in PLATFORMS if block.platform and not block.on(p)]
            listed = [Requirement(entry) for entry in checker.formula.lists["extra_packages"]]
            listed = [(canonicalize_name(requirement.name), requirement) for requirement in listed]
            for platform in others:
                if copy.name in checker.reachable([*(checker.main_requirements(platform) or []), *listed], platform):
                    raise Unrepairable(f"{label} is only a resource for {block.platform}, but {platform} needs it now: "
                                       "move it by hand")
            text = self.text[block.start:block.end]
            if copy.url != block.url:
                if len(blocks) > 1 or block.patched or not block.pypi:
                    raise Unrepairable(f"brew updated {label} outside of its platform block: move the change by hand")
                for key in ("url", "sha256"):
                    value = re.search(rf'^ +{key} "([^"]+)"', self.text[copy.start:copy.end], re.M)[1]
                    text = re.sub(rf'^( +{key} )"[^"]+"', rf'\1"{value}"', text, count=1, flags=re.M)
            rest = self.text[copy.end:].removeprefix("\n")
            if block.start < copy.start:
                self.text = self.text[:block.start] + text + self.text[block.end:copy.start] + rest
            else:
                rest = self.text[copy.end:block.start].removeprefix("\n") + text + self.text[block.end:]
                self.text = self.text[:copy.start] + rest
            actions.append(f"kept {label} {copy.version} in its platform block")
        return actions

    def repair(self):
        checker, findings = self.inspect()
        if not findings:
            return self.text
        before, seen = checker, {self.text}
        while self.resources(checker, findings) or self.unneeded(checker, findings):
            if self.text in seen:
                raise Unrepairable(f"the packages accept no common versions of {listing(sorted(self.chosen))}")
            seen.add(self.text)
            checker, findings = self.inspect()
        while self.unused(checker, before):
            checker, findings = self.inspect()
        self.order(checker, findings)
        self.environment(findings)
        checker = self.inspect()[0]
        bounds = checker.runtime_bounds()
        for tool, (version, *_) in sorted(self.chosen.items()):
            if rejected := {k: r for k, r in bounds[tool].items() if not r.specifier.contains(version)}:
                raise Unrepairable(f"{self.demands(tool, rejected)} at run time, but the build tools need {version}")
        self.extra_packages(checker)
        if left := [f for f in self.inspect()[1] if f.kind != "cap"]:
            raise Unrepairable("\n".join(f.message for f in left))
        return self.text

    def inspect(self):
        """The problems that the previous version did not have. A repair leaves the others alone."""
        checker, findings = inspect(self.text, self.index)
        return checker, new_findings(findings, self.base_findings)

    def vendor(self):
        """Prepare for a build tool as a resource when its formula does not support the formula's Python.

        That changes in core and not with a bump, so the previous version usually has the problem too. A formula that
        needs more than the usual edits is then left as it is. Returns whether all changes were for old problems.
        """
        checker, findings = inspect(self.text, self.index)
        fresh = {f.tool for f in new_findings(findings, self.base_findings)}
        for tool in sorted({f.tool for f in findings if f.kind == "python"}):
            formula, dependency = checker.formula, re.escape(checker.formula.brewed[tool])
            text, lines = re.subn(rf'^  depends_on "{dependency}" => :build(?: #.*)?\n', "", self.text, flags=re.M)
            path = rf'^    ENV\.append_path "PYTHONPATH", formula_opt_\w+\("{dependency}"\)/Language.*\n'
            text = re.sub(path, CYTHON_LINES if tool == "cython" else "", text, flags=re.M)
            # Meson looks for the cython command as well.
            meson = any((checker.facts(r) or {}).get("backend") == "mesonpy" for r in checker.everything())
            if lines != 1 or re.search(rf'"{dependency}"', text) or not formula.build_list or not formula.ordered or \
                    tool in COMPILED_TOOLS - {"cython"} or \
                    (meson and 'ENV.prepend_path "PATH", libexec/"bin"' not in formula.code):
                if tool in fresh:
                    raise Unrepairable("\n".join(f"{f.message} by hand" for f in findings if f.tool == tool))
                self.actions.append(f"kept the formula for {tool}, although it lacks this Python: install uses it in "
                                    "an unusual way, so replace it by hand")
                continue
            if tool == "cython" and "NO_CYTHON_COMPILE" not in text:
                text = text.replace("  def install\n", f"  def install\n{CYTHON_LINES}", 1)
            self.text = re.sub(r"\n{3,}", "\n\n", text)
            self.vendored.add(tool)
            self.actions.append(f"replaced the {checker.formula.brewed[tool]} formula, which does not have {tool} for "
                                f"Python {formula.python}")
            checker = Checker(Formula(self.text), self.index)
        return bool(self.vendored) and not fresh & self.vendored

    def unused(self, checker, before):
        """Remove a tool that was only there for a release of another tool that this repair replaced.

        Nothing else is removed: a sdist can compute further build requirements, which its metadata does not show.
        """
        formula, bounds = checker.formula, checker.runtime_bounds()
        if checker.main_requirements("linux") is None or not formula.ordered:
            return False
        needed = before.runtime_bounds()
        code = re.sub(r"^  pypi_packages (.*?)\n(?=\n|  [a-z])", "", formula.code, flags=re.M | re.S)
        for resource in formula.resources:
            name, replaced = resource.name, self.chosen.keys() | self.removed
            owners = {owner for owner, _ in needed[name]}
            if not owners or not owners <= replaced or not {owner for owner, _ in before.wanted[name]} <= replaced or \
                    name in checker.wanted or bounds[name] or checker.used_by_program(name) or \
                    resource.label != name or not resource.pypi or resource.kept or resource.patched or \
                    f'"{name}"' in code:
                continue
            self.text = self.text[:resource.start] + self.text[resource.end:].removeprefix("\n")
            if name in formula.build_list:
                self.build_list([n for n in formula.build_list if n != name])
            self.removed.add(name)
            self.added.discard(name)
            self.chosen.pop(name, None)
            self.actions.append(f"removed {name}, which only another release of {listing(sorted(owners))} needs")
            return True
        return False

    def resources(self, checker, findings):
        """Add or replace the resource block that one of the findings asks for. Returns whether that was needed."""
        before = self.text
        for finding in findings:
            if finding.kind in ("no-stanza", "missing", "version", "cap"):
                if finding.kind == "no-stanza":
                    self.restore(finding.tool, checker)
                elif finding.kind != "cap" or not checker.used_by_program(finding.tool):
                    self.provide(finding.tool, checker, optional=finding.kind == "cap")
                if self.text != before:
                    return True  # the text moved, so read it again
        return False

    def restore(self, label, checker):
        """Bring back a resource that the bump dropped although `install` uses it."""
        old = self.base.labels.get(label)
        if old is None:
            raise Unrepairable(f"install uses resource \"{label}\", which the previous version did not have either")
        if label != old.name:  # a second version of a tool, which brew cannot keep
            self.insert(label, self.base.text[old.start:old.end])
            self.actions.append(f"restored {label}")
        elif label in checker.wanted or (label in checker.formula.build_list and label not in self.base_checker.wanted):
            self.provide(label, checker)
        # Otherwise wait: another restored tool may need it.

    def unneeded(self, checker, findings):
        """Stop installing dropped tools that nothing needs any more."""
        names = [f.tool for f in findings if f.kind == "no-stanza"]
        kept = [n for n in checker.formula.build_list if n not in names]
        if other := [n for n in names if n not in checker.formula.build_list]:
            raise Unrepairable(f"the new version no longer depends on {listing(other)}, but install handles that "
                               "resource by name: remove that code")
        if names:
            self.build_list(kept)
            self.actions.append(f"removed {listing(names)}, which nothing needs any more")
        return bool(names)

    def provide(self, tool, checker, optional=False):
        """Add the newest release of a tool that every package accepts, or replace the one that some reject.

        An optional change is only for an upper bound of a build, and is left out when it does not suit everybody.
        """
        formula, current = checker.formula, checker.by_name[tool]
        if len(current) > 1 or any(r.label != tool or not r.pypi or r.kept or r.patched or r.scoped for r in current):
            if optional:
                return
            unmet = {o: r for o, r in checker.wanted[tool].items() if not r.specifier.contains(current[0].version)}
            raise Unrepairable(f"{self.demands(tool, unmet)}: {tool} {current[0].version} has a patch, another "
                               "source, a second version or a platform block, so change it by hand")
        if not current and tool not in self.base.labels:
            if (tool in COMPILED_TOOLS and tool not in self.vendored) or tool in self.base.lists["exclude_packages"]:
                raise Unrepairable(f"{self.demands(tool, checker.wanted[tool])}: {tool} takes more than a resource, "
                                   "add it by hand")
        build, runtime = checker.wanted[tool], checker.runtime_bounds()[tool]
        wanted = build | runtime
        if current and not optional and checker.main_requirements("linux") is None:
            raise Unrepairable(f"{self.demands(tool, wanted)}, but the main source does not state whether it needs "
                               f"{tool} {current[0].version} at run time")
        # Without build isolation pip does not enforce the bounds of build requirements, and all 16 merged bumps
        # that had a tool above its upper bound did build. So those only count when one release satisfies everybody.
        # Bounds at run time always count.
        python = formula.python
        release = self.index.newest(tool, [r.specifier for r in wanted.values()], python)
        if release is None and not optional:
            strict = [r.specifier for r in runtime.values()]
            release = self.index.newest(tool, strict + [checker.enforced[key] for key in build], python)
        if release is None and optional:
            return
        if release is None:
            raise Unrepairable(f"no release of {tool} satisfies every package: {self.demands(tool, wanted)}")
        version, entry = release
        if current and current[0].version == version:
            return
        newest = self.index.newest(tool, [], python)[0]
        self.chosen[tool] = version, newest == version, self.rejecting(wanted, newest)
        stanza = f'  resource "{tool}" do\n    url "{entry["url"]}"\n    sha256 "{entry["sha256"]}"\n  end\n'
        if current:
            self.text = self.text[:current[0].start] + stanza + self.text[current[0].end:]
            owners = self.rejecting(wanted, current[0].version)
            self.actions.append(f"changed {tool} from {current[0].version} to {version} for {listing(owners)}")
        else:
            self.insert(tool, stanza)
            self.added.add(tool)
            self.actions.append(f"added {tool} {version}")

    @staticmethod
    def rejecting(wanted, version):
        return sorted({owner for (owner, _), r in wanted.items() if not r.specifier.contains(version)})

    @staticmethod
    def demands(tool, wanted):
        return "; ".join(f"{owner} needs {text}" for (owner, text), requirement in sorted(wanted.items())
                         if requirement.specifier) or \
            f"{listing(sorted({owner for owner, _ in wanted}) or ['install'])} needs {tool}"

    def insert(self, label, stanza):
        """Put a resource block into the alphabetical group that brew maintains."""
        formula = Formula(self.text)
        group = [r for r in formula.resources if not r.scoped and not r.kept]
        after = next((r for r in group if r.label > label), None)
        if after:
            position = after.start
        elif group:
            position = group[-1].end
            stanza = "\n" + stanza
        else:
            position = re.search(r"^  (?:deny_network_access!|allow_network_access!|def )", self.text, re.M).start()
        self.text = self.text[:position] + stanza + ("\n" if not group or after else "") + self.text[position:]

    def build_list(self, names):
        """Rewrite `build_resources = %w[...]`, one name per line or wrapped, as it was."""
        match = re.search(r"^    build_resources = (%w\[.*?\])", self.text, re.S | re.M)
        single = re.fullmatch(r"%w\[\n(?: +\S+\n)+ +\]", match[1])
        array = "%w[\n" + "".join(f"      {n}\n" for n in names) + "    ]" if single else \
            word_array(names, 4, 22) if len(names) > 1 else f"%w[{names[0]}]"
        self.text = self.text[:match.start(1)] + array + self.text[match.end(1):]

    def order(self, checker, findings):
        """Install every tool before what needs it, and keep the present order where it works."""
        formula = checker.formula
        late = {f.tool for f in findings if f.kind == "order"}
        added = sorted(n for n in late | self.added if n in formula.labels and n not in formula.build_list)
        if not added and not late:
            return
        if not formula.build_list or not formula.ordered:
            if not late and all(n in formula.references for n in added):  # install names them one by one
                return
            raise Unrepairable("install has no plain `build_resources = %w[...]` list, so these need a place by hand: "
                               + listing(sorted(late | set(added))))
        labels, before = [*formula.build_list, *added], {}
        for label in labels:  # grows while the tools need further tools
            resource = formula.labels.get(label)
            needs = [checker.needs(resource, p) for p in PLATFORMS] if resource else []
            before[label] = {tool for found in needs for _, tool, _ in found}
            if resource and checker.hatch_plugin(resource.name):  # the next build may load it
                name = resource.name
                imported = [checker.closure(name, Requirement(name), platform) for platform in PLATFORMS]
                before[label] |= {tool for found in imported for _, tool, _ in found} - {name}
            present = {formula.labels[n].name for n in labels if n in formula.labels}
            labels += sorted(tool for tool in before[label] - present if tool in formula.labels)
        names = {formula.labels[n].name: n for n in labels if n in formula.labels}
        before = {label: {names[tool] for tool in tools if tool in names} - {label} for label, tools in before.items()}
        ordered, pending = [], list(labels)
        while pending:
            ready = next((label for label in pending if not before[label] & set(pending)), pending[0])
            ordered.append(ready)
            pending.remove(ready)
        if ordered != formula.build_list:
            self.build_list(ordered)
            self.actions.append(f"build order: {' '.join(ordered)}")

    def environment(self, findings):
        if any(f.kind == "environment" for f in findings):
            self.text = self.text.replace("  def install\n", "  def install\n" + SBOM_LINES, 1)
            self.actions.append(f"set {SBOM_VARIABLE}")

    def extra_packages(self, checker):
        """List the build tools, so that the next bump keeps them, with a pin where the newest release is wrong."""
        formula = checker.formula
        if not formula.refreshed:
            return
        entries = {canonicalize_name(Requirement(e).name): e for e in formula.lists["extra_packages"]}
        before = dict(entries)
        entries = {name: entry for name, entry in entries.items() if name not in self.removed}
        for tool in {*checker.unlisted(), *self.added}:
            entries.setdefault(tool, tool)
        for tool, (version, newest, _) in self.chosen.items():
            if tool in entries or not newest:
                entries[tool] = tool if newest else f"{tool}=={version}"  # brew cannot parse dotted ranges
        if entries == before:
            return
        order = [k for k in formula.lists if formula.lists[k] or (k == "package_name" and formula.package_name == "")]
        if "extra_packages" not in order:
            order.append("extra_packages")
        values = {"package_name": f'"{formula.package_name}"', "extra_packages": sorted(entries.values())}
        values["exclude_packages"] = formula.lists["exclude_packages"]
        pad = max(len(k) for k in order) + 1 if len(order) > 1 else 0
        lines = []
        for key in order:
            value = values[key]
            start = f"{key}:".ljust(pad)
            if not isinstance(value, str):
                value = word_array(value, 16 if pad else 2, 17 + len(start))
            lines.append(f"{start} {value}")
        line = "  pypi_packages " + (",\n" + " " * 16).join(lines) + "\n"
        notes = "".join(f"  # {listing(owners)} reject{'s' if len(owners) == 1 else ''} newer releases of {tool}.\n"
                        for tool, (_, newest, owners) in sorted(self.chosen.items())
                        if owners and not newest and entries[tool] != before.get(tool)
                        and not re.search(rf"^  #.*{re.escape(tool)}", self.text, re.M))
        if formula.packages_span:
            start, end = formula.packages_span
        else:
            first = re.search(r'^  (?:resource "|on_\w+ do\n    resource ")', self.text, re.M)
            start = end = first.start()
            line += "\n"
        self.text = self.text[:start] + notes + line + self.text[end:]
        self.actions.append("extra_packages: " + " ".join(sorted(entries.values())))


# --- Command line ---------------------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=("check", "repair"))
    parser.add_argument("formula", type=pathlib.Path)
    parser.add_argument("--base", type=pathlib.Path, help="the formula before the change")
    parser.add_argument("--metadata", type=pathlib.Path, help="recorded metadata to use instead of the network")
    args = parser.parse_args()
    if args.command == "repair" and not args.base:
        parser.error("repair needs --base")
    index = Index(json.loads(args.metadata.read_text()) if args.metadata else None)
    text = args.formula.read_text()
    base = args.base.read_text() if args.base else ""
    try:
        if args.command == "repair":
            repair = Repair(text, base, index)
            fixed = repair.run()
            for action in repair.actions:
                print(action)
            if fixed != text:
                args.formula.write_text(fixed)
            return 0
        checker, findings = inspect(text, index)
        inherited = inspect(base, index)[1] if base and findings else []
        fresh = [f for f in new_findings(findings, inherited) if f.kind != "cap"]
        for note in dict.fromkeys(checker.notes):  # what was not checked, or needs no action here
            print(f"note: {note}")
        for finding in findings:
            print(f"{'error' if finding in fresh else 'warning'}: {finding.message}")
        return 1 if fresh else 0
    except Unrepairable as error:
        print("error: " * (args.command == "check") + str(error))
        return 1
    except Unreachable as error:
        print(f"could not read package metadata: {error}")
        return 75


if __name__ == "__main__":
    sys.exit(main())
