class Litespeed < Formula
  desc "Local coding agent with multi-model workflows for terminal and browser"
  homepage "https://github.com/BerriAI/litespeed"
  url "https://github.com/BerriAI/litespeed/archive/refs/tags/v0.1.23.tar.gz"
  sha256 "1a0327dec9d8c9f40fa31cc0ab467d3a0ba9f02fa3fbfe7c3f0a682200d2266f"
  license "Apache-2.0"
  revision 1
  head "https://github.com/BerriAI/litespeed.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "35f73e8246b07224dab26ffb91f63288c4ab9861a112ff326db3a2530a6298bd"
    sha256 cellar: :any, arm64_tahoe:   "0d72f72459aa7b4bc51c0ba85a286a79999cf0b1c369f3331fd541243a3815ec"
    sha256 cellar: :any, arm64_sequoia: "d0328ba933dec62388a10462c2212d1b02f9148283e9f8aa7ebb1868f8accfe7"
    sha256 cellar: :any, arm64_linux:   "dbbe0b08e8b4958e512d9153f536bd4b4a57cf8982b5ed0a4b9e10ddb2fdbcaf"
    sha256 cellar: :any, x86_64_linux:  "bce5edbd668b3699a5f51a34e592ac692d2b53238fda0a4942788f4c471cd9d3"
  end

  depends_on "zig@0.16" => :build
  depends_on "bun"
  depends_on "node"

  # Must be the version that upstream's package-lock.json has for @opentui/core.
  resource "opentui" do
    url "https://github.com/anomalyco/opentui/archive/refs/tags/v0.5.11.tar.gz"
    sha256 "5c6263fccc41d2dce7dbfde0cdf358000d44c745bbde8a44013bcfc6674c0788"

    livecheck do
      url "https://raw.githubusercontent.com/BerriAI/litespeed/refs/tags/v#{LATEST_VERSION}/package-lock.json"
      strategy :json do |json|
        json.dig("packages", "node_modules/@opentui/core", "version")
      end
    end
  end

  # The terminal UI talks to its own server on localhost.
  allow_network_access! :test

  def fetch
    lock = JSON.parse((buildpath/"package-lock.json").read)
    locked_opentui = lock.dig("packages", "node_modules/@opentui/core", "version")
    native_opentui = resource("opentui").version.to_s
    if locked_opentui != native_opentui
      odie "The `opentui` resource is #{native_opentui}, but package-lock.json has #{locked_opentui}."
    end
    system "npm", "ci", "--no-audit", "--no-fund"
  end

  def install
    ENV.prepend_path "PATH", formula_opt_bin("node")
    system "npm", "run", "build"
    system "npm", "prune", "--omit=dev"

    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native = "#{os}-#{arch}"

    node_pty_prebuilds = buildpath/"node_modules/node-pty/prebuilds"
    if node_pty_prebuilds.exist?
      node_pty_prebuilds.each_child do |path|
        rm_r path if path.basename.to_s != native
      end
    end

    buildpath.glob("node_modules/@opentui/core-*").each do |path|
      rm_r path if path.basename.to_s != "core-#{native}"
    end

    # The launcher runs the terminal UI with node_modules/.bin/bun; use Homebrew's Bun, not the prebuilt one.
    rm_r buildpath/"node_modules/bun"
    rm_r buildpath/"node_modules/@oven"
    rm_r buildpath.glob("node_modules/.bin/{bun,bunx}", File::FNM_DOTMATCH)
    ln_s formula_opt_bin("bun")/"bun", buildpath/"node_modules/.bin/bun"

    # Bun runs the terminal UI from its TypeScript sources in `tui` and `shared`.
    libexec.install "bin", "dist", "node_modules", "shared", "tui", "package.json", "LICENSE",
                    "THIRD_PARTY_NOTICES.md"
    (libexec/"scripts").install "scripts/migrate-state.mjs"

    # Rebuild OpenTUI's native library with room for Homebrew bottle relocation.
    native_package = libexec/"node_modules/@opentui/core-#{native}"
    resource("opentui").stage do
      cd "packages/native" do
        system "sh", "scripts/prepare-zig-deps.sh"
        if OS.mac?
          old = "    });\n\n    " \
                "if (target.result.os.tag == .linux and optimize != .Debug) lib.build_id = .sha1;"
          new = "    });\n\n    " \
                "if (target.result.os.tag == .macos) lib.headerpad_max_install_names = true;\n    " \
                "if (target.result.os.tag == .linux and optimize != .Debug) lib.build_id = .sha1;"
          inreplace "build.zig", old, new
        end
        system "zig", "build", "-Doptimize=ReleaseFast"
        library = shared_library("libopentui")
        rm native_package/library
        native_package.install Dir["lib/*/#{library}"]
      end
    end

    (bin/"litespeed").write <<~SH
      #!/bin/bash
      # Upstream's installer uses the same directory; the default is inside the installation.
      if [[ -z "$LITESPEED_DATA_DIR" ]]; then
        export LITESPEED_DATA_DIR="$HOME/.local/share/litespeed-data"
        # Use the data that keep-old-data.mjs saved, but only for its owner and never instead of newer data.
        if [[ ! -e "$LITESPEED_DATA_DIR" && ! -L "$LITESPEED_DATA_DIR" && -O "#{var}/litespeed" ]]; then
          mkdir -p "$HOME/.local/share" && ln -s "#{var}/litespeed" "$LITESPEED_DATA_DIR"
        fi
      fi
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/bin/litespeed.mjs" "$@"
    SH
    chmod 0755, bin/"litespeed"

    # Version 0.1.23 kept its data in its own keg, which `brew upgrade` deletes after the post-install steps.
    # TODO: Remove this script, its step and test, and the link in the wrapper after 2027-12-31.
    (libexec/"keep-old-data.mjs").write <<~JS
      #!#{formula_opt_bin("node")}/node
      import { existsSync, lstatSync, readdirSync, renameSync, rmSync, statSync, symlinkSync, writeFileSync } from "node:fs";
      import { basename, join } from "node:path";

      const [rack = "#{rack}", target = "#{var}/litespeed"] = process.argv.slice(2);
      const present = (path) => lstatSync(path, { throwIfNoEntry: false }) !== undefined;
      const used = (data) => Math.max(...["litespeed.db", "litespeed.db-wal"]
        .map((name) => statSync(join(data, name), { throwIfNoEntry: false })?.mtimeMs ?? 0));
      const kegs = readdirSync(rack).map((version) => join(rack, version))
        .map((keg) => ({ keg, data: join(keg, "libexec/.litespeed"), keepme: join(keg, ".keepme") }))
        .filter(({ data }) => lstatSync(data, { throwIfNoEntry: false })?.isDirectory() && existsSync(join(data, "litespeed.db")))
        .sort((a, b) => used(b.data) - used(a.data));

      // `brew cleanup` keeps a keg while a path in its .keepme exists, so a failure below does not lose data.
      for (const { data, keepme } of kegs) writeFileSync(keepme, `${data}\\n`);
      // `brew reinstall` ignores .keepme and deletes the old keg, so move all data, the last used first.
      for (const { keg, data, keepme } of kegs) {
        const names = [target, `${target}-${basename(keg).replace(/\\.reinstall$/, "")}`];
        for (let i = 2; names.every(present); i++) names.push(`${names[1]}-${i}`);
        const destination = names.find((name) => !present(name));
        try {
          // Rename, never copy: a server that is still running goes on writing to the same SQLite files.
          renameSync(data, destination);
          symlinkSync(destination, data);
          rmSync(keepme);
          console.log(`Moved the data of a previous version to ${destination}`);
        } catch (error) {
          console.error(`Warning: could not move ${data} to ${destination}; copy the data before Homebrew deletes it. ${error.message}`);
          process.exitCode = 1;
        }
      }
    JS
    chmod 0755, libexec/"keep-old-data.mjs"
  end

  post_install_steps do
    run "keep-old-data.mjs", base: :libexec, print_stdout: true
  end

  def caveats
    <<~EOS
      Litespeed keeps its data in:
        ~/.local/share/litespeed-data
      Data from version 0.1.23, which was inside the Cellar, is moved to:
        #{var}/litespeed
      The first start links it to the directory above, unless that already exists.
      Data from other old versions is in #{var}/litespeed-<version>.
      Set LITESPEED_DATA_DIR to use one of these directories instead.
    EOS
  end

  test do
    require "io/console"
    require "pty"

    assert_match version.to_s, shell_output("#{bin}/litespeed --version")

    output = shell_output("#{bin}/litespeed --not-a-real-option 2>&1", 1)
    assert_match "Unknown option: --not-a-real-option", output

    rack = testpath/"rack"
    old_data = %w[0.1.22 0.1.23.reinstall].map { |version| rack/version/"libexec/.litespeed" }
    old_data.each(&:mkpath)
    old_data.each { |data| (data/"litespeed.db").write data.to_s }
    touch old_data.first/"litespeed.db", mtime: Time.now - 60
    system libexec/"keep-old-data.mjs", rack, testpath/"saved"
    assert_equal old_data.last.to_s, (testpath/"saved/litespeed.db").read
    assert_equal old_data.first.to_s, (testpath/"saved-0.1.22/litespeed.db").read

    # Without a command, the launcher starts a server and opens the terminal UI, which asks for a gateway first.
    ENV["TERM"] = "xterm-256color"
    ENV["LITESPEED_PORT"] = free_port.to_s
    ENV["LITESPEED_DATA_DIR"] = testpath/"data"
    ENV["LITESPEED_NO_UPDATE_CHECK"] = "1"
    screen = +""
    PTY.spawn(bin/"litespeed") do |reader, _writer, pid|
      reader.winsize = [30, 100]
      begin
        Timeout.timeout(60) { screen << reader.readpartial(4096) until screen.include?("Gateway base URL") }
      rescue EOFError, Errno::EIO, Timeout::Error
        flunk "The terminal UI did not start:\n#{screen}"
      end
    ensure
      server = screen.scrub[/Stop it with: kill (\d+)/, 1]
      Process.kill("TERM", server.to_i) if server
      Process.kill("KILL", pid)
    end
  end
end
