# Agent Instructions for chenrui333/homebrew-tap

This document helps coding agents produce high-quality PRs for formula and cask contributions to this tap. It follows homebrew-core conventions unless stated otherwise.

## Before Any PR

1. **Check for existing PRs** for the same formula: [open PRs](https://github.com/chenrui333/homebrew-tap/pulls)
2. Run `brew tap homebrew/core` if not already tapped; the overlap checks below need it

## Tap/Core Overlap Checks

- Treat a tap vs `homebrew/core` overlap as real only when both formulae point to the same upstream project.
- For quick screening, compare exact formula name plus `url` and `desc`; a name match alone is not enough.
- Re-verify any collision whose `url` or `desc` differs before proposing removal, rename, or dedupe work.
- Known exceptions in this tap:
  - `hello` is an intentional overlap and should be kept because it is used to test the tap formula infrastructure.
  - `kafka` is an intentional overlap because this tap needs Kafka 3.9.
  - `zookeeper` is an intentional overlap because this tap needs a JDK 21 build; the `homebrew/core` `openjdk`-based formula does not work for this use case.
  - `carton` is a name-only collision, not a real overlap: this tap packages `swiftwasm/carton`, while `homebrew/core` `carton` is the Perl CPAN dependency manager.

## Version Updates

Preferred method for version bumps:

```sh
brew bump-formula-pr --strict <formula> --url=<url> --sha256=<sha256>
# or
brew bump-formula-pr --strict <formula> --tag=<tag> --revision=<revision>
# or
brew bump-formula-pr --strict <formula> --version=<version>
```

This handles URL/checksum updates, commit message, and opens the PR automatically.

### Manual Version Updates

If manual editing is needed:

```sh
brew edit <formula>
# Update url and sha256 (or tag and revision)
# Leave `bottle do` block unchanged
```

Commit message: `foo 1.2.3`

## Formula Fixes

For bug fixes or improvements to existing formulae:

```sh
brew edit <formula>
# Make changes
# Leave `bottle do` block unchanged
```

Commit message: `foo: fix <description>` or `foo: <description>`

### Ruby Style Preferences

Prefer `Pathname` idioms where possible.

Examples:
```ruby
session_dir.mkpath
bin.install_symlink libexec.glob("bin/*")
```

### Build Dependencies

- Declare `depends_on "pkgconf" => :build` at the top level by default. `pkgconf` is a build tool, so keep it OS-agnostic unless the formula has a verified platform-specific build path that never invokes `pkg-config` elsewhere.
- Keep platform guards for the libraries that are actually platform-specific, such as Linux-only `glib` or `libsecret` dependencies.

### Python Dependency Reuse

When a Python formula can reuse a packaged dependency from Homebrew instead of vendoring it as a resource, prefer the shared formula dependency.

- For Pydantic v2 consumers, prefer:
  ```ruby
  depends_on "pydantic" => :no_linkage
  ```
- Do NOT add `depends_on "pydantic-core"`: there is no standalone `pydantic-core` formula in Homebrew; `pydantic-core` is provided by the `pydantic` formula.
- Remove vendored `pydantic`, `pydantic-core`, and their helper resources when they are satisfied by the shared `pydantic` formula.
- If the formula uses `pypi_packages`, exclude shared Python formula deps there as well so autobump can manage the remaining vendored resources cleanly. For example:
  ```ruby
  depends_on "certifi" => :no_linkage
  depends_on "pydantic" => :no_linkage

  pypi_packages exclude_packages: %w[certifi pydantic]
  ```
- Apply the same exclusion pattern to any other shared Python deps moved out of resources, such as `cryptography` or `rpds-py`.
- Prefer source tarballs for Python formula resources. Do not switch resources to wheels just to bypass isolated-build failures; fix the source build inputs or use shared Homebrew dependencies instead. Wheels are acceptable only when upstream has no usable sdist or there is a separately verified packaging reason.
- Vendor every build tool of the sdists, name them in install order in one `build_resources = %w[...]` list, and list each one in `pypi_packages extra_packages:`; `brew bump` deletes resources that it finds neither there nor among the runtime dependencies.
- Pin such an entry with `==` or a bound without dots (`flit-core==3.12.0`, `flit-core<4`). brew passes `cython>=3.2` to pip as `cython>=3-2`, so every bump of that formula fails.
- Keep the PyPI resource blocks contiguous: explain a pin above `pypi_packages`, not between blocks, and put a resource from elsewhere after them with a `livecheck` block. Otherwise `brew bump` stops with an error, or replaces the other source by PyPI's archive.
- Set `ENV["PYTHON_SBOM_DISABLE"] = "1"` in `install` when an sdist is built with `python-sbom-backend` (platformdirs 4.16 and newer).
- `depends_on "cython" => :build` only helps when core's formula has its package for the formula's Python. Otherwise add `cython` as a resource to the build tools and set `ENV["NO_CYTHON_COMPILE"] = "true"`. Autobump makes this change with the next version.
- When pip rejects the GitHub archive of a tag, for example for a symlink that leaves it, `brew bump` cannot refresh the resources. Use the repository with `tag:` and `revision:` as `url` instead.
- Run `python3 .github/scripts/python-resources.py check <formula.rb>` after changing Python resources, or `repair <formula.rb> --base <old.rb>` to add, pin and order the build tools. Formula CI runs the check before it builds and fails for problems that the base does not have. A tool newer than an upper bound is only a warning, because pip does not enforce it here. If the metadata asks for more than the build needs, add the `CI-skip-python-resources` label.
- Core formulae such as `pydantic`, `cryptography` and `rpds-py` only support the newest Pythons, so a formula that shares them breaks when core drops its `python@3.x`. The daily `shared-python-report.yml` run fails and lists such formulae; run `.github/scripts/shared-python-report.py` to check now. Move the formula to a supported Python if upstream allows it, otherwise vendor the packages, and add a `revision`. The same run reports `openspecui` when core's `openspec` is outside the range that it accepts.
- The same run fails when a bottle needs a library or symbol version that core no longer has, because core only rebuilds its own dependents. Add a `revision`, and update a paired source such as `pyarrow` (`apache-arrow`) or `torch` (`pytorch`) to core's version in the same PR. Bottles that only may need a rebuild are listed and do not fail the run: check that the named file still loads; if it does not, add a `revision`, or depend on `node@24` when an addon does not support the new Node.js.

### Linux `zlib` Dependency

- Do NOT use `uses_from_macos "zlib"`.
- Prefer:
  ```ruby
  on_linux do
    depends_on "zlib-ng-compat"
  end
  ```
- Keep this Linux-only unless the formula needs a separate macOS change for other reasons.

### When to Add a Revision

Add or increment `revision` when:
- Fix requires existing bottles to be rebuilt
- Dependencies changed in a way that affects the built package
- The installed binary/library behavior changes

Do NOT add revision for cosmetic changes (comments, style, livecheck fixes).

## New Formulae

```sh
brew create <url>
# Edit the generated formula
```

Commit message: `foo 1.2.3 (new formula)`

### Required Elements

- **Build source policy**: MUST build from source in the formula (e.g., `go build`, `cargo install`, `cmake`, etc.).
  - Do NOT package upstream prebuilt binaries/releases for formula installation.
  - If upstream only ships binaries and no buildable source path, raise it for manual review instead of adding the formula.
  - Go formulae that need to override Homebrew's default cgo behavior should prefer:
    ```ruby
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    ```
  - Do NOT set `ENV["CGO_ENABLED"] = "1"` unconditionally in Go formulae unless the formula has a separately verified requirement outside Linux ARM.
  - Rust binary formulae MUST use `cargo install` with `std_cargo_args` (for example `system "cargo", "install", *std_cargo_args`).
  - When the crate root is the current directory, use bare `*std_cargo_args` and do NOT pass `path: "."`.
  - Reserve `std_cargo_args(path: "...")` for crates that live in a subdirectory.
  - Do NOT hand-roll standard Rust binary installs with `cargo build` + `bin.install` when `std_cargo_args` applies.
  - Do NOT manually append `--locked` or `--path` when `std_cargo_args` is used.
  - Node.js formulae installed via `npm install` with `std_npm_args` MUST remove pre-built native binaries for non-native architectures after install to pass `brew audit`. Use the pattern:
    ```ruby
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native = "#{os}_#{arch}"  # or "#{os}-#{arch}" depending on module naming
    prebuild_dir = libexec/"lib/node_modules/<pkg>/node_modules/<native-mod>/build"
    prebuild_dir.each_child { |dir| rm_r(dir) if dir.basename.to_s != native }
    ```
  - Common offenders: `koffi` (uses `os_arch` underscored), `@napi-rs/*` and `@swc/*` (use `os-arch` hyphenated), `node-pty/prebuilds` (uses `os-arch` hyphenated).
  - Bun-based formulae: when the binary has `#!/usr/bin/env bun` shebang or requires Bun runtime, use `depends_on "bun"` and write a shell wrapper:
    ```ruby
    (bin/"foo").write <<~SH
      #!/bin/bash
      exec "#{Formula["bun"].opt_bin}/bun" "#{libexec}/src/main.ts" "$@"
    SH
    chmod 0755, bin/"foo"
    ```
  - TypeScript/npm packages: prefer the standard Homebrew npm install path:
    ```ruby
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
    ```
    Only add separate dependency-install or build steps when the source archive genuinely lacks required generated files. Keep those steps formula-specific and do not run `npm pack` manually.
  - npm `--min-release-age`: packages published < 1 day ago will fail `std_npm_args` in local builds. CI will pass once the package ages past the threshold; note this in the PR body when applicable.
  - Python formulae with Rust-based extensions (tiktoken, cryptography, hf-xet, or any maturin-built package) MUST add `depends_on "rust" => :build` so maturin can compile during pip install. Prefer using shared Homebrew deps (`depends_on "cryptography"`) over vendoring when a formula exists.
- **Test block**: MUST include at least TWO meaningful assertions — never a version-only test.
  - **First assertion**: ALWAYS try to add a version check, preferring `assert_match version.to_s, shell_output("#{bin}/foo --version")` when the binary supports `--version`.
  - If `--version` does not work, try realistic alternatives such as `version`, `-V`, or `-v` only when upstream documents them.
  - If no version command exists, add a formula-local comment:
    ```ruby
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    ```
  - Do NOT use a regex-only version check when `version.to_s` works.
  - **Second assertion**: MUST be a real functional check. Do NOT use `--help` as the functional test, and do NOT replace a missing functional test with a help-output assertion. Instead:
    - Run a non-destructive subcommand with predictable output (e.g. `list`, `status`, `info`)
    - For tools that need API keys: invoke with missing key and assert the error message
    - For parsers/formatters: feed a small input and assert expected output
    - For servers: assert startup error or config validation output
    - If no safe deterministic functional check exists, prefer a negative runtime test or leave a precise `FIXME` comment explaining what upstream capability is missing.
    - For a negative-path test, require the expected exit status and diagnostic. If a crash could satisfy the diagnostic, also assert that the output has no panic or crash marker.
  - Matching `--help` alone is NOT a functional test — it only proves the binary loads, not that it works.
  - Every test should include a concrete binary invocation, preferably the real installed binary under `#{bin}`.
  - For formulae installing multiple binaries, test the primary binary and either run or assert the existence of secondary binaries when appropriate.
  - Avoid tests that only check files, completions, or install paths unless the formula is specifically a completion/plugin formula.
  - Do NOT write tests that require interactive input, network access, or hang on CI
  - Prefer `shell_output` over `Open3.capture2e` unless piping stdin is required
  - Use `testpath` for temporary files
  - Do NOT override `HOME` in `test do` when Homebrew already provides the isolated test home.
  - In particular, do NOT set `ENV["HOME"] = testpath` or `ENV["HOME"] = testpath.to_s` in `test do`.
  - When a formula genuinely needs a custom `HOME` outside `test do` (for example during install-time completion generation), scope it to the smallest possible block with `with_env` or a command-scoped override instead of mutating global `ENV`.
  - Prefer no `HOME` override whenever possible.
  - For TUI formulae, prefer non-interactive stdout/stderr/stdin checks. Use `pipe_output`, `shell_output(... 2>&1)`, or `Open3.capture2e` only when stdin/stderr handling is genuinely needed.
  - For TUI tests, feed minimal stdin such as `q\n`, an empty config, a sample input file, or a known invalid input to force deterministic output.
  - For Kubernetes, Docker, cloud, database, or daemon clients, do NOT require a real cluster, daemon, cloud account, or database. Use invalid config, missing credentials, empty kubeconfig, invalid endpoint, or missing runtime dependency and assert the expected error.
    ```ruby
    (testpath/"kubeconfig").write("")
    output = shell_output("KUBECONFIG=#{testpath}/kubeconfig #{bin}/foo status 2>&1", 1)
    assert_match "expected error", output
    ```
  - For GUI applications (GTK4, Electron, Qt) that hang on `--version` without a display server, still attempt a negative runtime check (e.g. invalid option, missing config). If no deterministic invocation is possible without a display, add:
    ```ruby
    # FIXME: GUI binary requires a display server; replace with a runtime check when headless mode is available.
    ```
- **Network sandbox**: every formula MUST declare `deny_network_access!` or a scoped `allow_network_access!` (for example `allow_network_access! :test`) with a one-line comment justifying why that phase needs the network.
- **Completions policy**: Add shell completion support when upstream CLI supports it.
  - Use Homebrew DSL: `generate_completions_from_executable`.
  - Go/Cobra CLIs: use `shell_parameter_format: :cobra` when upstream supports the standard Cobra `completion <shell>` form; it includes PowerShell by default.
  - Do NOT combine an explicit `"completion"` argument with `shell_parameter_format: :cobra`; that generates `completion completion <shell>`.
  - Keep custom Go completion syntax when upstream does not expose the standard Cobra `completion <shell>` form, such as `completion --shell <shell>` or non-Cobra frameworks.
  - Rust CLIs: use `shell_parameter_format: :clap` when the binary supports Homebrew's `COMPLETE=<shell>` invocation; otherwise keep the explicit `"completion"`, `"completions"`, or `"--completions"` command/flag form used by upstream.
  - Python CLIs: use `shell_parameter_format: :click` when the binary supports Click's `_<PROG>_COMPLETE=<shell>_source` invocation; use `:typer` for Typer CLIs that expose `--show-completion <shell>`.
  - Do NOT use completion generation as the formula's functional test.
  - In `test do`, avoid `completion`, `completions`, or shell-completion assertions unless the formula is itself a completion/plugin formula with no normal binary behavior.
  - For completion/plugin-only formulae, test installed completion/plugin files directly and, when possible, shell-load them in a deterministic way.

### Shell Plugin Formulae

- For shell plugins that are not standalone executables (for example Oh My Zsh or Bash plugin repos), package the plugin assets with `pkgshare.install` instead of pretending the repo is a normal binary formula.
- Prefer adding a small installer wrapper in `bin/` when upstream's install story is "copy these plugin files into a plugin directory".
- For Oh My Zsh-style plugins, use a deterministic test with a fake `ZSH_CUSTOM` directory under `testpath`, run the installer wrapper, and assert that the plugin files were copied into the expected plugin directory.
- If the plugin needs multiple files (for example `*.plugin.zsh`, helper `*.zsh`, or a `lib/` directory), install and copy the full runtime set; do not package only the entrypoint file.
- Add caveats that point users to the installer wrapper or the `pkgshare` source path instead of telling them to clone the repo manually.

### Library Packaging Guidance

- Prefer installing **shared libraries** (`.dylib`/`.so`) when upstream supports both shared and static builds.
- Avoid static-only installs unless upstream cannot build shared libraries, or there is a clear technical reason documented in the formula.
- If upstream lacks `install()` rules, manual installation is acceptable, but still prefer installing the shared artifact when available.

- **Service block**: If the software can run as a daemon, server, agent, listener, worker, or proxy, include a `service do` block.
  - Place `service do` after `def install` and before `test do`.
  - Verify the service command is stable, foreground-compatible where Homebrew expects it, and does not require interactive setup.
  - Do NOT invent a broken service block if upstream lacks a usable daemon mode.
  - Prefer `run [opt_bin/"foo", ...]`, plus `keep_alive true` only when appropriate.
  - Add `working_dir`, `log_path`, or `error_log_path` when needed by upstream runtime behavior.
  ```ruby
service do
  run [opt_bin/"foo", "start"]
  keep_alive true
end
  ```

- **Livecheck**: Prefer default behavior. Only add a `livecheck` block if automatic detection fails.

- **Head support**: Include when the project has a development branch:
  ```ruby
head "https://github.com/org/repo.git", branch: "main"
  ```
  Git repositories MUST specify `branch:`.
  - If local tap intake is blocked only because the current environment falsely rejects an otherwise-valid GitHub `head` URL, prefer omitting `head` in this tap rather than stalling the formula on local transport validation noise.

### Batch Packaging Notes

- Keep batch packaging work to one formula per PR. In a June 2026 batch, `reqlog`, `memtui`, `hulak`, `diffyml`, `kite-tui`, `quokka`, `epiq`, `har-viewer`, and `croft` each landed as separate PRs through `pr-pull`.
- Before packaging a candidate, check both `homebrew/core` and this tap for an existing exact package. Skip exact overlaps; for example, `herdr` and `quien` already existed in `homebrew/core`.
- Do not package upstream prebuilt Homebrew casks or portable release archives as formulae. If upstream has no clean source-build path, leave it for manual review; `pwndbg` was skipped for this reason because upstream's Homebrew distribution used prebuilt casks and the formula source path was not clean enough.
- A branch that was already merged through `pr-pull` may be rebased onto latest `main` with the original formula commit skipped as a duplicate. Confirm the formula commit and bottle commit are on `main` before treating that as resolved.
- For Kotlin/Native or C++ interop formulae that hardcode Linux static `libstdc++.a` paths, check every Gradle and cinterop definition file for linker options. The `har-viewer` Linux x86 fix required replacing both the app Gradle linker option and `ftxui_c.def`.
- If Linux x86 fails against Homebrew GCC's static `libstdc++.a` with `getentropy` or other missing GLIBC symbols, prefer linking against the brewed shared `libstdc++.so` with an explicit `rpath` and runtime `depends_on "gcc"`. Kotlin/Native invokes `ld.lld` directly, so use linker flags such as `-rpath <dir>`, not compiler-driver flags such as `-Wl,-rpath,<dir>`.
- If `ld.lld` rejects Homebrew `libstdc++.so` references with `disallowed by --no-allow-shlib-undefined`, pass `--allow-shlib-undefined` directly to the linker.

## Required Validation (All PR Types)

All checks MUST pass locally before opening a PR:

```sh
# Build from source (required)
HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_FROM_API=1 brew install --build-from-source <formula>

# Run tests
brew test <formula>

# Linkage check
brew linkage --test <formula>

# Audit (existing formula)
brew audit --strict <formula>

# Audit (new formula only)
brew audit --new <formula>

# Style check
brew style <formula>
```

## Merge Path

- Every new formula PR MUST go through the `pr-pull` process. Never use `CI-syntax-only` or `CI-no-bottles` for new formulae. Existing formula PRs that are not labeled `CI-syntax-only` also MUST go through `pr-pull`.
  - This includes new formulae, version bumps, revision rebuilds, and formula fixes that should produce or refresh bottles.
  - After checks pass, wait for the test workflow to add `pr-pull`, then let the publishing workflow add the bottle commit to the PR branch. Do not merge bottle-producing PRs before that bottle commit lands and its CI reruns; afterward, merge through the repository's normal merge policy.
  - Formula PRs explicitly labeled `CI-no-bottles` still require `pr-pull` and all required checks on the current head, but the publishing workflow skips bottle commits and the formula-merge workflow can merge once those checks pass. Use this only when the formula already has the required bottle metadata or the change intentionally does not require a bottle refresh.
- Never force-push `main` to `main`.
  - `git push --force-with-lease` is only for PR head branches that you explicitly verified are not `main`.
  - When updating `main`, use a normal `git push origin main`.
  - If local `main` and `origin/main` diverge, run `git pull --rebase origin main`, resolve conflicts locally, and then push normally.
- Manual merges of formula changes are acceptable only for **existing** formula PRs explicitly labeled `CI-syntax-only`, meaning CI should run syntax checks only and no bottle-producing build should occur. `CI-no-bottles` PRs merge through the automated formula-merge workflow, not manually.
- If a new formula lands on `main` without a `bottle do` block, open a one-formula follow-up PR that only adds or increments `revision` to force a fresh bottle build, and wait for its published bottle commit before merging it through the repository's normal merge policy.

### Publish and CI Recovery

- The published-bottle head is tracked by the `homebrew-tap/published-bottle-head` commit status. Do not post marker comments or approvals to record it.
- For exact published-head review before merge, opt in with `CI-hold-published-head` before the publisher's pre-push admission. Source qualification and bottle upload remain unchanged; the publisher adds `in progress` only after verifying the pushed or recovered bottle head, before recording published success.
  - No workflow merges a PR while `CI-hold-published-head` or `in progress` is present; this includes `CI-no-bottles` and cask PRs. Removing the labels is not an approval: a PR that ever carried `CI-hold-published-head` merges only at a head for which the repository owner set a successful `homebrew-tap/final-review` commit status after the last of these labels was added. A new push or a new hold needs a new status. Other PRs merge without one unless the repository variable `REQUIRE_FINAL_REVIEW` is `true`.
  - After current-head CI, final-HEAD review, and exact bottle verification pass, set the status first, then remove both labels; the removal starts the merge. If no label is left to remove, dispatch `formula-merge.yml` (`publish-cask.yml` for a cask). Existing formula updates retain anonymous verification; new formulae may use authenticated verification while their package is private.
    ```sh
    gh api -X POST repos/chenrui333/homebrew-tap/statuses/<full reviewed SHA> -f state=success -f context=homebrew-tap/final-review -f description="<what was checked>"
    ```
  - Set `state=failure` the same way to withdraw a review. No workflow may set a successful one. The sweep below warns about heads that wait for a review.
- Pull requests that change `.github/` are merged by a person. `final-review.yml` marks every new head of one with a pending `homebrew-tap/final-review` status. Do not merge before the owner's own successful status replaces it, and set that only when every change the PR depends on is merged and proven on a real run.
- Publications of different PRs run in parallel; events and dispatches of one PR queue behind each other. Publish refuses to upload while another open `pr-pull` PR changes the same formula: close that PR or remove its `pr-pull` label, then re-dispatch.
- PR titles must not contain `$`, backtick or `;` (publish rejects them); rename the PR and re-dispatch publish.
- Never close and reopen a PR to retrigger CI: closing deletes the head branch, and restoring it means recreating the ref.
- If an already-published head needs a non-bottle change, push a new commit and add `CI-no-bottles`; publish skips bottles and formula-merge merges once checks pass.
- If publish stalls, re-dispatch it with `gh workflow run publish.yml -f pr_number=<N>`; it recovers existing BrewTestBot bottle commits only if the bottles verify; otherwise, push a new source commit. Manual dispatch tolerates bottles already uploaded to GHCR by an attempt that failed before pushing the bottle commit (`already exists!`). If `refs/pull/<N>/head` is lost, re-push the existing SHAs with `--force-with-lease`.
- The sweep below re-dispatches a publish run that failed before it uploaded anything (for example on an exhausted API quota, or when `raw.githubusercontent.com` keeps refusing the image schemas `brew pr-upload` needs) once, at least an hour later. A run that may have uploaded a bottle always needs a maintainer.
- Reruns reuse the original merge commit and workflow definition. Push a new head to pick up workflow fixes from `main`.
- `formula-merge.yml` decides from the event payload whether an event can lead to a merge, and takes no runner otherwise. A label change made with `GITHUB_TOKEN` sends no event, so set the labels it depends on (`pr-pull`, `CI-published-bottle-commits`, `CI-no-bottles`, `in progress`) with the maintainer token.
- GitHub can drop the event behind a step (`pr-pull` labeled, bottle-commit `synchronize`, CI `workflow_run`), leaving a green PR open with no run to rerun. `pr-pull-sweep.yml` re-dispatches publish or formula-merge once per head for such PRs and warns about the ones it cannot repair; `gh workflow run pr-pull-sweep.yml -f dry_run=true` only reports. Its publish dispatches pass `repair=false`, so a first publication still fails on any upload error.
  - A formula-merge run started by a PR event ends without merging while formula CI is unfinished; the completion of that CI starts the run that merges.
  - The merge gate reads every CI run on the head, so a cancelled run on a published head blocks the merge even when a later run there passed. The sweep reruns the cancelled run itself, twice at most, one run per PR and sweep; after that it only warns. To stop such a PR, add `in progress` instead of cancelling its CI; a published head that is held for review with both labels still gets its short check.
  - A publish run that ended before CI finished on the head does not count as that head's attempt, so the sweep re-dispatches it.
  - The sweep also reruns runner-starved formula and cask CI runs that `rerun-starved-jobs.yml` never handled or whose four immediate reruns starved as well. Later attempts start at least six hours after the previous one failed, up to attempt 8, for runs created within the last 14 days, and never while four or more macOS test jobs are waiting for a runner. After that, push a new head.
  - Scheduled events are delivered rarely here, so the sweep also runs ten minutes after formula CI finishes on a PR branch, at most about six times an hour; dispatch it manually if a PR is still stalled 30 minutes after its CI finished.
- If CI never starts on a published bottle head, replay the push without changing SHAs: `git push --force-with-lease=<branch>:<bottle-sha> origin <source-sha>:refs/heads/<branch>`, then `git push origin <bottle-sha>:refs/heads/<branch>`. Do not use "Update branch": a merge commit is not a published head, and its rebuilt bottles fail upload with `already exists!`.
- `Bottles are for <formula> <N+1> but formula is <N>` means `main` bumped the formula after the branch was cut: remove `pr-pull`, rebase onto `main`, and push with lease.
- test-bot logs install/test failures as warnings for platforms without an existing bottle, so a green job can hide them; check finished runs for `failed-bottles_*` artifacts and read the logs.
- A `sha256`-only change fails `brew audit --git`; use a `url ... tag:, revision:` source instead.
- tap-syntax runs `brew style`, which needs `shellcheck`, `shfmt`, and `actionlint` from Linux bottles; under simulated macOS they would build from source and stall.

## PR Triage Workflow

For formula patch PR triage, follow this exact sequence:

1. Run brew ops and ensure all pass:
   ```sh
   HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_FROM_API=1 brew install --build-from-source <formula>
   brew test <formula>
   brew linkage --test <formula>
   brew audit --strict <formula>   # or --new for new formulae
   brew style <formula>
   ```
   - If any step fails, patch the PR branch with the smallest formula fix and rerun the full brew-ops chain until all steps pass.
   - When testing on Linux/macOS `*.upterm.dev` remote runners, do not run `exit`, `logout`, or close the session after brew ops; keep the runner alive for follow-up commands.
   - When using rerun-backed debug workflows, always attach to the current attempt's job/session rather than an older rerun attempt.
   - On a fresh remote runner connection, start with harmless probes such as `pwd` and `uname -a` before heavier commands.
   - Do not lead with `set -euo pipefail` before confirming the runner's working directory and the paths you plan to use actually exist on that runner.
   - Do not reference workstation-local paths such as `/private/tmp/...` or `/Users/...` on the runner; use heredocs, `scp`, or create the needed files directly on the runner first.
2. Commit on the PR head branch with a short, concise formula patch:
   ```sh
   branch="$(gh pr view --json headRefName -q .headRefName)"
   git switch "$branch"
   git add Formula/<path>/<formula>.rb
   git commit -m "<formula>: <short fix>"
   ```
3. Squash commits while preserving the BrewTestBot-compatible commit subject header:
   ```sh
   base="$(gh pr view --json baseRefName -q .baseRefName)"
   header="$(git log --reverse --format=%s "origin/${base}..HEAD" | head -n1)"
   # Squash as needed, but keep the final first line equal to "$header"
   git log -1 --pretty=%s
   ```
4. Force-update the PR head branch safely:
   ```sh
   test "$branch" != main
   git push --force-with-lease origin "$branch"
   ```
   - If a global Git config rewrites `https://github.com/` pushes to `git@github.com:` and SSH auth is unavailable, use
     `env GIT_CONFIG_GLOBAL=/dev/null git push -u https://github.com/<owner>/<repo> "$branch"`
     instead of rewriting `origin`.
5. Mark the PR with `CI-no-fail-fast`:
   ```sh
   pr="$(gh pr view --json number -q .number)"
   gh pr edit "$pr" --add-label CI-no-fail-fast
   ```
6. For any formula PR not labeled `CI-syntax-only`, stop after the branch is green and labeled correctly, then wait for `publish.yml` to add the bottle commit to the PR branch and for CI to rerun against that head before merging through the repository's normal merge policy.
   - Do NOT merge a bottle-producing formula PR before its bottle commit lands.
   - If the goal is to regenerate missing bottles for a merged formula, open a one-formula `revision` follow-up PR and wait for its published bottle commit before merging it through the repository's normal merge policy.
7. If triaging many open PRs, dedupe only version-bump PRs for the same formula by keeping only the latest one.
   - Apply this only to PR titles in version-bump format (`<formula> <version>`), and skip non-version PRs such as `foo: fix ...`.
   - Prefer `brew close-superseded-prs --apply` for this cleanup when it fits; it dry-runs by default and handles both PRs already covered by `main` and older open bump PRs superseded by a more recently opened bump.
   ```sh
   repo="<owner>/<repo>"
   gh pr list --repo "$repo" --state open --limit 1000 --json number,title,createdAt > /tmp/open_prs.json
   jq -r '
     # Version-bump titles only: "<formula> <version>"
     map(select(.title | test("^[^: ]+ [0-9]"))) |
     sort_by(.createdAt) |
     group_by(.title | capture("^(?<formula>[^ ]+) ").formula)[] |
     select(length > 1) |
     (.[-1].number | tostring) as $keeper |
     .[0:-1][] |
     "\(.number) \($keeper)"
   ' /tmp/open_prs.json > /tmp/superseded_pr_pairs.txt
   ```
8. For each older PR, comment + label + close:
   ```sh
   repo="<owner>/<repo>"
   while read -r old_pr keeper_pr; do
     [ -n "$old_pr" ] || continue
     printf 'Superseded by #%s\n' "$keeper_pr" > "/tmp/pr-${old_pr}-superseded.md"
     gh pr comment "$old_pr" --repo "$repo" --body-file "/tmp/pr-${old_pr}-superseded.md"
     gh pr edit "$old_pr" --repo "$repo" --add-label superseded
     gh pr close "$old_pr" --repo "$repo"
   done < /tmp/superseded_pr_pairs.txt
   ```

## PR Template Checklist

You MUST verify all items before submitting:

- [ ] Followed this document
- [ ] Commits follow [commit style guide](https://docs.brew.sh/Formula-Cookbook#commit)
- [ ] No existing [open PRs](https://github.com/chenrui333/homebrew-tap/pulls) for same change
- [ ] Built locally with `HOMEBREW_NO_INSTALL_FROM_API=1 brew install --build-from-source`
- [ ] Tests pass with `brew test`
- [ ] New formula tests assert its version when available and exercise concrete behavior, not help or completion output
- [ ] Linkage passes with `brew linkage --test`
- [ ] Audit passes with `brew audit --strict` (or `--new` for new formulae)
- [ ] Style passes with `brew style`

## Commit Message Format

- Version update: `foo 1.2.3`
- New formula: `<formula_name> <version> (new formula)`
  - Example: `ls-hpack 2.3.4 (new formula)`
- Fix/change: `foo: fix <description>` or `foo: <description>`
- First line MUST be 50 characters or less
- Reference issues with `Closes #12345` in commit body if applicable

## PR Hygiene

### MUST

- One formula or cask change per PR — always create a dedicated branch and open a separate PR for each formula/cask, even when working on multiple in the same session
- Never commit formula or cask changes directly to `main`; always use a PR branch
- Keep diffs minimal and focused
- Provide only essential context in PR description
- For any formula PR not labeled `CI-syntax-only`, use the `pr-pull` path so the publishing workflow adds the bottle commit to the PR branch before final integration through the repository's normal merge policy. New formulae must publish before merging; private GHCR packages may remain private until an authorized batch visibility operation.

### MUST NOT

- Edit `bottle do` blocks (managed by BrewTestBot)
- Batch unrelated formula or cask changes into a single PR
- Include large logs or verbose output in PR body
- Add non-Homebrew usage caveats in PR body
- Include unrelated refactors or cleanups
- Do not merge bottle-producing formula PRs with `gh pr merge` before the published bottle commit lands and its CI reruns.

## PR Description Template

Keep it minimal:

```
Built and tested locally on [macOS version/Linux].

[One sentence describing the change if not obvious from title.]
```

## GitHub Body Formatting

When using `gh` to create/edit PRs or issues:

- Prefer `--body-file` with a heredoc-generated markdown file to preserve newlines.
- Avoid passing escaped `\n` in quoted `--body` strings.
- If inline body text is required, use single quotes around the full body to avoid shell interpolation.

## Tap Maintenance Helpers

For recurring maintenance work in this tap, prefer the repo-local helpers under `cmd/` when they fit:

- `brew migrate-python <formula>`
  - For tap-local Python migration PRs.
  - Works against `chenrui333/tap`, refreshes resources with `brew update-python-resources2`, pushes the branch, and opens the PR.
- `brew check <formula>`
  - Shortcut for `brew audit --strict --git --online --fix`.
  - Bare formula names are resolved to `chenrui333/tap/<formula>`.
- `brew patch <url>`
  - Fetches a patch URL, computes the SHA-256, and prints a `patch do` block for formula edits.
- `brew close-superseded-prs`
  - Dry-runs stale formula bump cleanup by default.
  - With `--apply`, comments, labels `superseded`, and closes formula bump PRs that are covered by `main` or superseded by a more recently opened bump PR for the same formula.

If a helper does not match the job cleanly, fall back to the explicit `brew`/`gh` commands in this document instead of forcing the helper into a workflow it was not built for.

## Tap Worktree Hygiene

- Do not leave tap PR worktrees under Homebrew's tap discovery path, such as `$(brew --repository)/Library/Taps/<owner>/homebrew-tap.<branch>`.
- Homebrew can treat those branch worktrees as separate taps, which can make `brew update` fail with `HOMEBREW_UPDATE_BEFORE_*` or `HOMEBREW_UPDATE_AFTER_*` update-report errors.
- For temporary tap PR worktrees, use an out-of-discovery location such as `$(brew --prefix)/var/homebrew-tap-worktrees/<owner>-tap/<date>/...`, or move finished worktrees there with `git worktree move`.
- After batch formula validation, uninstall only the top-level formulae installed for that session, then verify with:
  ```sh
  brew update
  brew tap --verbose
  brew autoremove --dry-run
  ```

## Renovate And Autobump Ownership

- Formula version bumps are owned by [autobump-formula.yml](.github/workflows/autobump-formula.yml). Keep Renovate from opening `Formula/**` update PRs; if Renovate proposes a formula update, close it as a duplicate of the BrewTestBot/autobump PR or update [.github/renovate.json5](.github/renovate.json5).
- Scheduled formula autobumps open about eight pull requests per run, or only three while six or more macOS test jobs are already waiting for a runner. The next run continues with the first formula that was left. The job summary counts the deferred formulae. To bump one now, dispatch the workflow with its name; requested formulae are never deferred.
- A formula with seven or more version bumps in the last 14 days gets at most one scheduled bump per rolling 24 hours, straight to the newest version; the job summary lists the waiting ones. The limits are at the top of `.github/scripts/autobump-cooldown.js`. For a security fix or an urgent compatibility update, dispatch the workflow with the formula's name: requested formulae ignore the cooldown.
- Autobump repairs the build tools of a Python formula before it opens the pull request, and opens none if a person has to decide. The job summary gives the reason under "Waiting for a person"; such a formula is tried once a day, when its file changes, or when you dispatch the workflow with its name.
- Autobump refuses a version that upstream released before ours, such as a stray tag `141.0` after `0.169.0`, and a first number that jumps absurdly without support from upstream's latest release. It compares dates from GitHub, npm, PyPI and crates.io, and lists refused bumps under "Waiting for a person". Usually `livecheck` needs a regex that skips the stray tag. If the version is right, bump the formula by hand.
- Autobump takes no version from a GitHub repository in `url`, `head` or `livecheck` that now belongs to another owner, or that is not the repository it was before, for example because somebody took its name. The job summary lists these under "Waiting for a person". Check the new owner, then update the formula's address. If the address stays the same, dispatch the workflow with the formula's name and `accept_new_source`. PyPI, crates.io, npm, other hosts and casks are not checked.
- A `bump-*` branch without an open pull request blocks that version. Autobump deletes it if all its commits are by BrewTestBot, and otherwise reports `orphaned-branch`.
- Cask autobumps run on Linux, where brew cannot audit macOS apps, so cask CI audits them first. If it reports another minimum macOS version, change `depends_on macos:` in the pull request. A cask gets no newer bump while its pull request is open, so fix or close a failing one.
- Autobump labels the pull request of a cask whose `livecheck` has a `throttle` with `ci-skip-livecheck`, because a newer version can appear before cask CI runs. The label also turns off the check of the minimum macOS version.
- Do not add `Casks/**` to Renovate ignore rules just to mirror `Formula/**`. Renovate's current Homebrew manager does not scan casks, and leaving `Casks/**` visible preserves future native cask support. Cask bumps remain owned by [autobump-cask.yml](.github/workflows/autobump-cask.yml) unless the repo intentionally changes policy.
- Formula autobumps run on Linux, so `pypi_packages` formulae get the resources that their dependencies need on Linux (for example `jeepney` and `secretstorage` for `keyring`). A bump drops resources that are needed only on macOS, such as `rumps` and `pyobjc-core` in `lemonade`. Do not list `pyobjc` packages in `extra_packages`: pip cannot read their metadata on Linux, so every bump would fail. Bump such a formula by hand on macOS.

## Workflow Maintenance

- Generated maintenance workflows must publish changes through dedicated `automation/*` PR branches and must never force-push or directly update `main`. These bot-owned branches may be refreshed from current `origin/main` with an explicit `--force-with-lease`; never force `main` or contributor PR branches.
- For platform-aware formula build matrices, inspect changed formula files before trusting coarse triage labels. Mixed platform-only and portable formula changes, or formulae containing both `depends_on :linux` and `depends_on :macos`, must use the full matrix. Use `linux-only` or `macos-only` labels only as a fallback when formula contents cannot be inspected.
- `link-checker.yml` fails a pull request only for broken links that its base tree does not already contain; inherited ones are warnings there and still fail the scheduled and `main` runs. Fix those in the formula (new `homepage`, `deprecate!` or `disable!`) instead of adding them to `lychee.toml` exclusions.
- A pull request or manual dispatch (`-f macos=true`) that builds on both platforms starts its macOS builds (`build-formula-macos` in `tests.yml`) after its Linux builds finish, and skips them when no Linux build passed; `formula-conclusion` stays red in that case. Platform-only formulae and merge groups start every build at once. "Re-run failed jobs" on a failed Linux build also reruns the macOS builds, because they depend on it.
- Those later macOS builds skip `brew test` when every Linux build of the same change passed it for every formula. The log, an annotation and the job summary name each test that was not run. They still compile, install, bottle, audit, check linkage and upload. Formulae with macOS- or Linux-specific code (such as `on_macos`, `on_linux`, `OS.mac?`, `OS.linux?`, `OS.kernel_name`, `MacOS` or `darwin`) keep their macOS test. To test everything on macOS again, set `SKIP_MACOS_TESTS` in `.github/scripts/environment.js` to `false`. They also skip looking for dependents when no formula in this tap depends on the changed ones.
- A `CI-no-bottles` pull request builds and tests on Linux only when every changed formula is the same as on its base apart from comments and its `test`, `livecheck`, `deprecate!`, `disable!`, `pypi_packages`, `homepage` and `head` statements, has Linux bottles and would skip its macOS test anyway. The formula's `url` may name another owner or repository on the same host if its checksum, or its tag and revision, stays the same; resource URLs may not change. Such a run uploads no bottles; after removing `CI-no-bottles`, rerun all jobs.
- For workflows where a dependency job intentionally runs only on pull requests, keep non-PR events explicitly allowed through skipped dependency jobs. Do not require a PR-only job to have `success` on `push`, `schedule`, or `workflow_dispatch` events.
- When pinning a workflow container to a specific Ubuntu generation, pin the host runner to the matching `ubuntu-<version>` label instead of `ubuntu-latest`. YAML workflow container references should use Renovate-maintained digests; JS-generated dynamic container values may use Homebrew's `main` tag only when a nearby comment explains why a floating tag is intentional.
- macOS test jobs clone `homebrew/core` (and `homebrew/cask`) without history through `.github/scripts/clone-taps.sh`; full clones took them six minutes or more. Run it after `setup-homebrew`, and do not run `brew update` afterwards, because it rejects such clones. `tests.yml` repeats the remaining steps of `Homebrew/actions/pre-build` on macOS, so compare them when updating that action.

## CI Failures

- Reproduce failures locally before debugging
- Read error messages and annotations in "Files changed" tab
- Check complete build log in "Checks" tab if needed
- For Linux failures, use the [Homebrew Docker container](https://github.com/Homebrew/homebrew-core/blob/HEAD/CONTRIBUTING.md#homebrew-docker-container)
- Use qualified `<tap>/<cask>` names for `brew fetch`, `brew install`, `brew uninstall`, and `brew cask-ci` operations; cask file paths and unqualified tokens may not resolve. Before testing a checked-out cask, compare its source SHA-256 with the qualified cask's `ruby_source_checksum` metadata so a registered tap cannot silently select a stale recipe.
- If stuck, comment describing what you've tried

### Restarting GitHub Actions Runs

- For tap PR check refreshes, use the repo-local skill at `skills/restart-github-actions-runs/SKILL.md`.
- Prefer the helper:
  ```sh
  skills/restart-github-actions-runs/scripts/restart_pr_actions.sh --repo chenrui333/homebrew-tap <pr> [<pr> ...]
  ```
- The helper prefers a safe empty-amend + `git push --force-with-lease` on verified same-repo PR head branches, and falls back to `gh run rerun` when the head branch is missing or otherwise not safe to push.
- If GitHub HTTPS pushes are being rewritten to SSH by global git config and SSH auth is unavailable, run the helper or any manual PR-branch push under `env GIT_CONFIG_GLOBAL=/dev/null` instead of changing `origin`.
- Never edit workflow files just to restart checks.
- Never force-push `main`.

### GitHub Package Visibility

- For GitHub package visibility changes, use the repo-local skill at `skills/github-package-visibility/SKILL.md`.
- Use Playwright MCP with an existing signed-in browser session when available.
- Verify the owner/account context first, change one package before batching, and keep committed examples generic.
- Confirm completion from the filtered `private` packages view after the run.

## AI Disclosure

If AI assisted with the PR, check the AI checkbox in the PR template and briefly describe:
- How AI was used
- What manual verification was performed

## References

- [Formula Cookbook](https://docs.brew.sh/Formula-Cookbook)
- [homebrew-core CONTRIBUTING.md](https://github.com/Homebrew/homebrew-core/blob/HEAD/CONTRIBUTING.md)
- [How to Open a PR](https://docs.brew.sh/How-To-Open-a-Homebrew-Pull-Request)
