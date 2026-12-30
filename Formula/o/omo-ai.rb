class OmoAi < Formula
  desc "Standalone Oh My OpenAgent coding agent, Senpi edition"
  homepage "https://github.com/code-yeongyu/oh-my-openagent"
  url "https://github.com/code-yeongyu/oh-my-openagent/archive/refs/tags/v5.1.203.tar.gz"
  sha256 "7175422b914ec2e084f743f7214176cf7f75f425d577292f1ae532c81f322bb0"
  # The launcher/engine are MIT; the bundled OpenAgent plugin is SUL-1.0.
  license :cannot_represent
  head "https://github.com/code-yeongyu/oh-my-openagent.git", branch: "dev"

  # Betas get the same kind of tag as stable versions, but no GitHub release.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8b8bfc022bcfc8cceefabd2c766f440185dda5a5fad0cf110ca7772dc2c1fbae"
    sha256 cellar: :any, arm64_tahoe:   "1d2eaa8530f23ffced9d2a52d6ea7a44b3599d1e9d2187594082fcbb3997f40d"
    sha256 cellar: :any, arm64_sequoia: "c26501c7ffeac5b3120fa10c8b48267173324a12770be22a9e8e6db85c7c6511"
    sha256 cellar: :any, arm64_linux:   "699dc54cfcf531e0226ae49a71d9ff7a5c190bd8c350a0490934ea1a65532ee7"
    sha256 cellar: :any, x86_64_linux:  "95577787b88ae4301425fa747f4a54d7c6d015e94000d9673ae830b4b3c09571"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "zig" => :build
  depends_on "bun"
  depends_on "fd"
  depends_on "node"
  depends_on "ripgrep"

  on_linux do
    depends_on "libseccomp" => :build
    depends_on "python@3.15" => :build
    depends_on "bubblewrap"
    depends_on "libxcb"
    depends_on "socat"
  end

  # Must be the version that upstream's bun.lock has for @opentui/core.
  resource "opentui-native" do
    url "https://github.com/anomalyco/opentui/archive/refs/tags/v0.9.19.tar.gz"
    sha256 "5f0f2d5cd4334d75a6c856454576013701f003c9b74a6bff55c65d67580899b6"

    livecheck do
      url "https://raw.githubusercontent.com/code-yeongyu/oh-my-openagent/refs/tags/v#{LATEST_VERSION}/bun.lock"
      regex(%r{"@opentui/core@v?(\d+(?:\.\d+)+)"}i)
      strategy :page_match
    end
  end

  # Upstream builds each @code-yeongyu/senpi npm release from its v<version> tag.
  # `brew bump` re-pins this resource to the release the new launcher locks.
  resource "senpi" do
    url "https://github.com/code-yeongyu/senpi/archive/refs/tags/v2026.12.29-3.tar.gz"
    sha256 "27348d49011d65e5b9541917ee0a21a42b5c306e71836b0fcc6138dea34945c8"

    livecheck do
      url "https://raw.githubusercontent.com/code-yeongyu/oh-my-openagent/refs/tags/v#{LATEST_VERSION}/packages/omo-native/package.json"
      strategy :json do |json|
        json.dig("dependencies", "@code-yeongyu/senpi")
      end
    end
  end

  resource "sandbox-helper-sources" do
    url "https://github.com/anthropics/sandbox-runtime/archive/refs/tags/v0.0.83.tar.gz"
    sha256 "9bb4cab0985daaf33d9f227539a2e58da4073100d0a71bb9a278b2ec71523190"
  end

  resource "designpowers" do
    url "https://github.com/Owl-Listener/designpowers/archive/3870170c68db654261d5d0aaafe9f18e1d68c149.tar.gz"
    sha256 "4ff70be34e93a91869f0f7b2e0e261aac52dadece10b030c385a657f2e6ceea1"
  end

  resource "open-design" do
    url "https://github.com/nexu-io/open-design/archive/cf58d3857424853f2307c92566c48cdd314c2c12.tar.gz"
    sha256 "d5dbcea952691a23aa02dd8663b176c4613881466ceb903b1dc8bb004bf35224"
  end

  resource "taste-skill" do
    url "https://github.com/Leonxlnx/taste-skill/archive/bada7b70eb0c0f0d59ebfeac5c3022d54646b0eb.tar.gz"
    sha256 "fb58ff3c84739e8438184e15917023d93fe3a87eb3eeb98a003f8b3bb79d5411"
  end

  deny_network_access!

  def fetch
    bun = formula_opt_bin("bun")/"bun"
    resource("senpi").stage(buildpath/"senpi")
    # The launcher imports the exact engine release it locks; fail before any dependency download.
    locked_engine = JSON.parse((buildpath/"packages/omo-native/package.json").read)
                        .dig("dependencies", "@code-yeongyu/senpi")
    staged_engine = JSON.parse((buildpath/"senpi/packages/coding-agent/package.json").read).fetch("version")
    if staged_engine != locked_engine
      odie <<~EOS
        Senpi resource #{staged_engine} does not match locked #{locked_engine}.
        Pin the `senpi` resource to:
          https://github.com/code-yeongyu/senpi/archive/refs/tags/v#{locked_engine}.tar.gz
      EOS
    end
    resource("opentui-native").stage(buildpath/"opentui-native")
    # OpenTUI's JavaScript cannot load the native library of another version; fail before any dependency download.
    locked_opentui = (buildpath/"bun.lock").read.scan(%r{"@opentui/core@(\d[^"]*)"}).flatten.uniq
    native_opentui = JSON.parse((buildpath/"opentui-native/packages/native/package.json").read).fetch("version")
    if locked_opentui != [native_opentui]
      odie <<~EOS
        OpenTUI resource #{native_opentui} does not match locked #{locked_opentui.join(", ")}.
        Pin the `opentui-native` resource to the version that bun.lock has for @opentui/core:
          https://github.com/anomalyco/opentui/archive/refs/tags/v<version>.tar.gz
      EOS
    end
    system bun, "install", "--frozen-lockfile", "--ignore-scripts"
    cd "packages/lsp-daemon" do
      system "npm", "ci", "--ignore-scripts", "--no-audit", "--no-fund"
    end
    cd "senpi" do
      system bun, "install", "--frozen-lockfile", "--ignore-scripts"
      system "cargo", "fetch", *std_cargo_fetch_args
    end
    cd "opentui-native/packages/native" do
      system "sh", "scripts/prepare-zig-deps.sh"
      system formula_opt_bin("zig")/"zig", "build", "--fetch"
    end
  end

  def install
    bun = formula_opt_bin("bun")/"bun"
    platform = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    host = "#{platform}-#{arch}"
    # Compile the real native core, including audio/Yoga integrations, with relocatable Mach-O padding.
    native_name = OS.mac? ? "libopentui.dylib" : "libopentui.so"
    native_arch = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    native_os = OS.mac? ? "macos" : "linux"
    native_target = "#{native_arch}-#{native_os}"
    cd "opentui-native/packages/native" do
      inreplace "build.zig", "if (target.result.os.tag == .linux and optimize != .debug)",
                "if (target.result.os.tag == .macos) shared.headerpad_max_install_names = true;\n    " \
                "if (target.result.os.tag == .linux and optimize != .debug)"
      system formula_opt_bin("zig")/"zig", "build", "-Doptimize=ReleaseFast", "-j#{ENV.make_jobs}"
      (libexec/"opentui").install "lib/#{native_target}/#{native_name}"
    end
    buildpath.glob("**/node_modules/@opentui/core-*", File::FNM_DOTMATCH).each do |pkg|
      next unless pkg.exist?

      if pkg.basename.to_s == "core-#{host}"
        rm pkg/native_name
        ln_s libexec/"opentui"/native_name, pkg/native_name
      else
        rm_r pkg
      end
    end
    # Claude Code is an optional external integration, not a source-built part of this package.
    # Senpi already falls back to CLAUDE_CODE_EXECUTABLE or the user's claude on PATH.
    rm_r buildpath.glob("**/node_modules/@anthropic-ai/claude-agent-sdk-{darwin,linux,win32}-*")
    rm_r buildpath.glob("**/node_modules/.bun/@anthropic-ai+claude-agent-sdk-{darwin,linux,win32}-*@*")
    cd "senpi" do
      ENV["CARGO_NET_OFFLINE"] = "true"
      # Both NAPI packages expose only cdylib/rlib targets, not installable executables.
      system "cargo", "build", "--release", "--locked", "--lib", "-p", "senpi-pty", "-p", "senpi-grep"
      extension = OS.mac? ? "dylib" : "so"
      pty = buildpath/"senpi/packages/pty/native/prebuilds"
      grep = buildpath/"senpi/packages/coding-agent/native/prebuilds"
      rm_r pty
      rm_r grep if grep.exist?
      (pty/host).mkpath
      (grep/host).mkpath
      cp "target/release/libsenpi_pty.#{extension}", pty/host/"senpi_pty.#{host}.node"
      cp "target/release/libsenpi_grep.#{extension}", grep/host/"senpi_grep.#{host}.node"
      if OS.mac?
        # Use Homebrew's selected SDK for framework lookup too, not xcrun's newer default SDK.
        with_env("SDKROOT" => ENV.fetch("HOMEBREW_SDKROOT")) do
          system "bash", "packages/tui/native/darwin/build.sh"
        end
      else
        system "bash", "packages/tui/native/linux/build.sh"
      end
      buildpath.glob("senpi/packages/tui/native/*/prebuilds/*").each do |dir|
        rm_r dir if dir.basename.to_s != host
      end
      system "node", "scripts/build-all.mjs", "--pm", "bun"
      rm_r "target"
    end

    # Replace the registry engine with our source-built tree, including workspace-local imports.
    engine = buildpath/"senpi/packages/coding-agent"
    workspace = (buildpath/"senpi/packages").children.select { |dir| (dir/"package.json").file? }
    workspace.each do |dir|
      name = JSON.parse((dir/"package.json").read).fetch("name")
      names = [name]
      names << "@code-yeongyu/senpi-pty" if dir.basename.to_s == "pty"
      names << "@code-yeongyu/senpi-tui" if dir.basename.to_s == "tui"
      names.each do |package|
        buildpath.glob("**/node_modules/#{package}", File::FNM_DOTMATCH).each do |entry|
          rm_r entry
          ln_s dir.relative_path_from(entry.dirname), entry
        end
      end
    end
    resources.reject { |r| %w[senpi opentui-native sandbox-helper-sources].include?(r.name) }.each do |r|
      r.stage buildpath/"packages/shared-skills/upstreams/#{r.name}"
    end
    # Exact gitlink source resources are already staged; no mutable git checkout is needed.
    inreplace "packages/omo-codex/plugin/scripts/materialize-shared-upstreams.mjs",
              "await initSubmodules({ strict })", "// Pinned submodules staged by Homebrew."
    inreplace "package.json", "npm --prefix packages/lsp-daemon ci && ", ""
    system bun, "run", "build:materialize-frontend"
    system bun, "run", "build:lsp-daemon"
    system bun, "run", "build:ast-grep-mcp"
    system bun, "script/build-service-auth.ts"
    system bun, "script/build-reflection-lock.ts"
    system bun, "run", "build:omo-native"
    ENV["OMO_SENPI_PATCH_ROOT"] = engine
    system "node", "packages/omo-native/bin/senpi-patch.mjs"
    if OS.linux?
      # The optional ARM package contains only musl objects. Build the native Node-API
      # variant from its bundled C++ source; Bun cannot consume a V8-ABI addon.
      node_gyp = formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js"
      with_env("ENABLE_V8_FUNCTIONS" => "false") do
        pattern = "**/node_modules/msgpackr-extract"
        buildpath.glob(pattern, File::FNM_DOTMATCH).map(&:realpath).uniq.each do |package|
          relative = package.relative_path_from(buildpath.realpath)
          odie "Native extractor resolved outside the build tree" if relative.to_s.start_with?("../")
          cd package do
            system formula_opt_bin("node")/"node", node_gyp, "rebuild",
                   "--nodedir=#{formula_opt_prefix("node")}",
                   "--python=#{formula_opt_bin("python@3.15")}/python3.15", "--jobs=#{ENV.make_jobs}"
          end
          odie "Source native extractor was not built" unless (package/"build/Release/extract.node").file?
        end
      end
      # Keep GNU selectors/metadata, source PTY/grep, OpenTUI audio/Yoga and native MessagePack.
      %W[
        @oxc-parser/binding-linux-#{arch}-musl
        @oxfmt/binding-linux-#{arch}-musl
        @oxlint/binding-linux-#{arch}-musl
        @rolldown/binding-linux-#{arch}-musl
        lightningcss-linux-#{arch}-musl
      ].each do |package|
        buildpath.glob("**/node_modules/#{package}", File::FNM_DOTMATCH).each { |path| rm_r path }
      end
      pattern = "**/node_modules/@msgpackr-extract/msgpackr-extract-linux-#{arch}/node.*.musl.node"
      # Bun exposes the same optional object through multiple package-directory aliases.
      buildpath.glob(pattern, File::FNM_DOTMATCH).map(&:realpath).uniq.each do |path|
        relative = path.relative_path_from(buildpath.realpath)
        odie "Native optional binary resolved outside the build tree" if relative.to_s.start_with?("../")
        rm path
      end
    end
    # The SDK selects only its host Linux helper; Darwin uses /usr/bin/sandbox-exec instead.
    pattern = "**/node_modules/@anthropic-ai/sandbox-runtime"
    seccomp_arches = %w[arm64 x64]
    buildpath.glob(pattern, File::FNM_DOTMATCH).map(&:realpath).uniq.each do |package|
      relative = package.relative_path_from(buildpath.realpath)
      odie "Sandbox SDK resolved outside the build tree" if relative.to_s.start_with?("../")
      vendor = package/"vendor"
      if OS.linux?
        sdk_version = JSON.parse((package/"package.json").read).fetch("version")
        helper_version = resource("sandbox-helper-sources").version.to_s
        odie "Sandbox helper source version mismatch" if sdk_version != helper_version
        seccomp_arches.each { |cpu| rm_r vendor/"seccomp"/cpu }
        resource("sandbox-helper-sources").stage do
          cp "vendor/build-common.ts", vendor
          cp_r "vendor/seccomp-src", vendor
        end
        cd package do
          inreplace "vendor/seccomp/build.ts" do |s|
            s.gsub! "../build-common.js", "../build-common.ts"
            # Homebrew supplies libseccomp and the C runtime through shared libraries.
            s.gsub! "'-static', ", ""
          end
          # Upstream's Bun builder generates and embeds the BPF filters for the host.
          system bun, "vendor/seccomp/build.ts"
        end
        odie "Source sandbox helper was not built" unless (vendor/"seccomp"/arch/"apply-seccomp").executable?
      else
        rm_r vendor/"seccomp"
      end
    end
    # Do not ship the root package's optional upstream standalone executables.
    rm_r buildpath.glob("node_modules/oh-my-opencode-*")
    rm_r buildpath.glob("node_modules/.bun/oh-my-opencode-*@*")
    buildpath.glob("**/node_modules/koffi/build/koffi/[!.]*", File::FNM_DOTMATCH).each do |dir|
      rm_r dir if dir.basename.to_s != "#{platform}_#{arch}"
    end
    buildpath.glob("**/node_modules/**/prebuilds/[!.]*", File::FNM_DOTMATCH).each do |dir|
      rm_r dir unless [host, "#{host}-gnu"].include?(dir.basename.to_s)
    end
    if OS.mac?
      # Preserve host NAPI library APIs while allowing ordinary Mach-O install-name relocation.
      bindings = [
        ["@oxc-parser", "parser", "liboxc_parser_napi.dylib"],
        ["@oxc-resolver", "resolver", "liboxc_resolver_napi.dylib"],
        ["@rolldown", "rolldown-binding", "librolldown_binding.dylib"],
      ]
      bindings.each do |scope, native_basename, dylib_name|
        pattern = "**/node_modules/#{scope}/binding-darwin-#{arch}"
        buildpath.glob(pattern, File::FNM_DOTMATCH).map(&:realpath).uniq.each do |pkg|
          native_file = pkg/"#{native_basename}.darwin-#{arch}.node"
          relative_file = native_file.relative_path_from(buildpath.realpath)
          odie "Native binding resolved outside the isolated build tree" if relative_file.to_s.start_with?("../")
          binding_version = JSON.parse((pkg/"package.json").read).fetch("version")
          destination = libexec/"native/#{scope.delete_prefix("@")}-#{binding_version}/#{native_basename}.node"
          unless destination.exist?
            destination.dirname.mkpath
            cp native_file, destination
            ln_s "#{native_basename}.node", destination.dirname/dylib_name
          end
          rm native_file
          installed_file = libexec/relative_file
          ln_s destination.relative_path_from(installed_file.dirname), native_file
        end
      end
    end

    libexec.install "packages", "node_modules", "senpi", "package.json", "LICENSE.md", "THIRD-PARTY-NOTICES.md"
    (libexec/"HOMEBREW-MODIFICATIONS").write <<~EOS
      Homebrew builds Senpi, its PTY/grep/clipboard addons, and the OMO plugin from pinned sources.
      Frontend submodules are staged from immutable source resources; dependency installation
      happens during fetch, and the registry Senpi engine is replaced by the source-built tree.
      OpenTUI's real native core is rebuilt from pinned Zig source with relocatable linker padding,
      without its optional FFmpeg video decoder.
      On Linux, MessagePack's Node-API accelerator and the matching sandbox-runtime C/BPF
      helper are rebuilt from source; Darwin's sandbox-exec implementation is unchanged.
    EOS
    (bin/"omo").write <<~SH
      #!/bin/bash
      export OMO_RUNTIME=node OMO_TELEMETRY=0 OMO_SEND_ANONYMOUS_TELEMETRY=0
      export PATH="#{formula_opt_bin("node")}:#{formula_opt_bin("fd")}:#{formula_opt_bin("ripgrep")}:$PATH"
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/packages/omo-native/bin/omo.js" "$@"
    SH
    chmod 0755, bin/"omo"
  end

  def caveats
    <<~EOS
      This installs the standalone Senpi edition (omo), not the OpenCode plugin.
      Optional Claude Code integration requires your own separately installed Claude Code.
      The bundled OMO plugin uses the source-available Sustainable Use License 1.0.
      The upstream daemon always detaches and explicitly does not support foreground services.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/omo --version")
    ENV["OMO_AGENT_DIR"] = testpath/"agent"
    shell_output("#{bin}/omo daemon status --json", 3)
    (testpath/"native-pty.mjs").write <<~JS
      import { TerminalSession } from "#{libexec}/senpi/packages/pty/dist/index.js";
      const session = new TerminalSession({
        command: "/bin/sh",
        args: ["-c", "printf homebrew-pty"],
        cwd: process.cwd(),
        timeoutMs: 5000,
      });
      let output = "";
      let timer;
      const received = new Promise((resolve, reject) => {
        timer = setTimeout(() => reject(new Error("native PTY output timeout")), 5000);
        session.onData((chunk) => {
          output += chunk.toString();
          if (output.includes("homebrew-pty")) resolve();
        });
      });
      try {
        session.start();
        if (session.backend !== "native") throw new Error("source-built native PTY was not selected");
        const [result] = await Promise.all([session.waitExit(), received]);
        if (result.exitCode !== 0 || result.timedOut) throw new Error("native PTY child failed");
        console.log(output);
      } finally {
        clearTimeout(timer);
        await session.terminate({ graceMs: 100, forcedGraceMs: 500 });
      }
    JS
    assert_match "homebrew-pty", shell_output("#{formula_opt_bin("node")}/node native-pty.mjs")
    (testpath/"native-opentui.mjs").write <<~JS
      const { TextRenderable } = await import(Bun.resolveSync("@opentui/core", "#{libexec}"));
      const { createTestRenderer } = await import(Bun.resolveSync("@opentui/core/testing", "#{libexec}"));
      // The renderer opens the source-built library and binds every native function.
      const { renderer, renderOnce, captureCharFrame } = await createTestRenderer({ width: 24, height: 2 });
      try {
        renderer.root.add(new TextRenderable(renderer, { content: "homebrew-opentui" }));
        await renderOnce();
        console.log(captureCharFrame());
      } finally {
        renderer.destroy();
      }
    JS
    assert_match "homebrew-opentui", shell_output("#{formula_opt_bin("bun")}/bun native-opentui.mjs")
    if OS.linux?
      (testpath/"native-msgpack.cjs").write <<~JS
        const { createRequire } = require("node:module");
        const { dirname } = require("node:path");
        // Follow the plugin's actual locked Effect -> MessagePack dependency chain.
        const plugin = Bun.resolveSync("@opencode-ai/plugin", "#{libexec}");
        const effect = Bun.resolveSync("effect", dirname(plugin));
        const msgpackr = Bun.resolveSync("msgpackr", dirname(effect));
        const native = createRequire(msgpackr)("msgpackr-extract");
        const bytes = Uint8Array.from([0xa1, 0x61, 0xa2, 0xc3, 0xa9]);
        const actual = native.extractStrings(0, bytes.length, bytes.buffer);
        if (JSON.stringify(actual) !== JSON.stringify(["a", "é"])) {
          throw new Error("source native MessagePack extraction failed");
        }
        console.log("source native MessagePack", actual);
      JS
      system formula_opt_bin("bun")/"bun", testpath/"native-msgpack.cjs"
    end
  end
end
