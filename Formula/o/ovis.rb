class Ovis < Formula
  desc "Browser and phone client for herdr terminal workspaces"
  homepage "https://github.com/ovis-sh/ovis"
  url "https://github.com/ovis-sh/ovis/archive/refs/tags/v0.5.19.tar.gz"
  sha256 "34840bd42f29ac99beaa923494ad7c873661bff4fd4866ffbf8cbff4fd7c2a86"
  license "MIT"
  head "https://github.com/ovis-sh/ovis.git", branch: "main"

  # Upstream also tags other components, such as `pty-sidecar-<commit>`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6869f04502ff75392db15b28431349433a966cdfe8b3e1959fb4051578a851f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "406ab98b6b0ab71f4e289e369090943633688358c6b4fdd6d81198dbb1ddeb10"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "309f56ae4224215e96c5cae8222f9a2f347c4402ceec136bb8596cd9d8f7939b"
    sha256 cellar: :any,                 arm64_linux:   "05088e5b941b9a8a60b79c3f69e2e624db0b798ce4664d57ab11c2d403dfb853"
    sha256 cellar: :any,                 x86_64_linux:  "59782be6890f00bb600228c1c3c2582244f8d00879127332cfcf4688bf17d1c4"
  end

  depends_on "rust" => :build
  depends_on "bun"
  depends_on "herdr"
  depends_on "openssh"

  # Fetch the locked packages and crates, and exercise the loopback web server.
  allow_network_access! [:build, :test]

  def install
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
    system "bun", "run", "build"
    # Ship what the server and its command line load, without the build tools and optional prebuilt bindings.
    rm_r "node_modules"
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts", "--production", "--omit", "optional",
                  "--filter", "ovis", "--filter", "@ovis/cli"
    system "cargo", "install", *std_cargo_args(path: "crates/pty-sidecar")
    (libexec/"apps").install "apps/cli", "apps/host", "apps/tui"
    libexec.install "bunfig.toml", "dist", "node_modules", "package.json", "packages", "scripts", "server", "skills"

    # Without arguments this is the server; the skills that it gives to coding agents call `ovis <command>`.
    # Commands run in any project, so they skip its Bun settings. On macOS the prefix can be Homebrew's own
    # Git checkout, which `ovis start` would otherwise take for the Ovis source and offer to update.
    (bin/"ovis").write <<~SH
      #!/bin/bash
      export OVIS_PTY_SIDECAR_BIN="#{opt_bin}/ovis-pty-sidecar"
      if [[ $# -eq 0 ]]; then
        exec "#{formula_opt_bin("bun")}/bun" "#{libexec}/apps/host/index.ts"
      fi
      export GIT_CEILING_DIRECTORIES="#{HOMEBREW_CELLAR}"
      exec "#{formula_opt_bin("bun")}/bun" "--config=#{libexec}/bunfig.toml" --no-env-file \\
        "#{libexec}/apps/cli/plugin.ts" "$@"
    SH
    chmod 0755, bin/"ovis"
  end

  service do
    run opt_bin/"ovis"
    keep_alive true
    working_dir var
    environment_variables PATH: std_service_path_env
    log_path var/"log/ovis.log"
    error_log_path var/"log/ovis.log"
  end

  test do
    require "open3"

    assert_match version.to_s, shell_output("#{bin}/ovis --version")

    # The programs for connected PCs must come from the current repository, not from its old name.
    script = "import { bundleManifestSource } from '#{libexec}/apps/host/services/machines/remote-bundle.ts'; " \
             "console.log(await bundleManifestSource('linux-x64'))"
    assert_match %r{\Ahttps://github\.com/ovis-sh/ovis/releases/download/remote-v\d+/manifest\.json$},
                 shell_output("#{formula_opt_bin("bun")}/bun -e \"#{script}\"")

    ENV["PORT"] = free_port.to_s
    ENV["HOST"] = "127.0.0.1"
    ENV["OVIS_STATE_DIR"] = testpath/"state"
    ENV["OVIS_TELEMETRY"] = "0"
    pid = spawn bin/"ovis", [:out, :err] => (testpath/"server.log").to_s
    begin
      sleep 1
      output = shell_output("curl --retry 10 --retry-connrefused --retry-delay 1 -fsS http://127.0.0.1:#{ENV["PORT"]}/")
      assert_match "<html", output
      assert_match "Ovis", output
      assert_match "PTY host: Rust (#{opt_bin}/ovis-pty-sidecar)", (testpath/"server.log").read
      Open3.popen3((bin/"ovis-pty-sidecar").to_s, "80", "24",
                   "/bin/sh", "-c", "printf homebrew-native-pty") do |_stdin, stdout, _stderr, wait_thread|
        assert_match "homebrew-native-pty", stdout.read
        assert_predicate wait_thread.value, :success?
      end
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
