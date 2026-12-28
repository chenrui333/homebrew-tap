class Ovis < Formula
  desc "Browser and phone client for herdr terminal workspaces"
  homepage "https://github.com/ovis-sh/ovis"
  url "https://github.com/ovis-sh/ovis/archive/refs/tags/v0.4.21.tar.gz"
  sha256 "bc5f2d79acef4c4100658b63df3f452fc29e2cd4a38ddc93cafbcb1e466ec47e"
  license "MIT"
  revision 1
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

  depends_on "python@3.14" => :build
  depends_on "rust" => :build
  depends_on "bun"
  depends_on "herdr"
  depends_on "node"
  depends_on "openssh"

  # Fetch frontend/native dependencies and exercise the loopback web server.
  allow_network_access! [:build, :test]

  def install
    ENV["npm_config_build_from_source"] = "true"
    # The @lydell distribution contains only prebuilds; use the same upstream
    # node-pty API with its published C++ sources for the fallback PTY engine.
    inreplace "package.json", '"@lydell/node-pty": "1.1.0"',
                              '"@lydell/node-pty": "npm:node-pty@1.1.0"'
    # Upstream moved, so whoever controls the old name could supply the programs that these files download.
    if build.stable?
      inreplace %w[server/remote-bundle.ts scripts/pty-sidecar.ts],
                "https://github.com/devswha/ovis/releases/download",
                "https://github.com/ovis-sh/ovis/releases/download"
    end
    system "bun", "install", "--ignore-scripts"
    system "bun", "run", "build"
    # Ship runtime dependencies only, not build-only platform prebuilt bindings.
    rm_r "node_modules"
    system "bun", "install", "--production", "--ignore-scripts"
    cd "node_modules/@lydell/node-pty" do
      system "npm", "rebuild", "--build-from-source"
      rm_r "prebuilds" if File.directory?("prebuilds")
    end
    system "cargo", "install", *std_cargo_args(path: "crates/pty-sidecar")
    libexec.install "server", "shared", "integrations", "scripts", "dist", "node_modules", "package.json"
    (bin/"ovis").write <<~SH
      #!/bin/bash
      export OVIS_PTY_SIDECAR_BIN="#{opt_bin}/ovis-pty-sidecar"
      export PATH="#{formula_opt_bin("node")}:$PATH"
      exec "#{formula_opt_bin("bun")}/bun" "#{libexec}/server/index.ts" "$@"
    SH
    chmod 0755, bin/"ovis"
  end

  service do
    run opt_bin/"ovis"
    keep_alive true
    working_dir var
    log_path var/"log/ovis.log"
    error_log_path var/"log/ovis.log"
  end

  test do
    require "open3"

    if build.stable?
      script = "import { bundleManifestSource } from '#{libexec}/server/remote-bundle.ts'; " \
               "console.log(await bundleManifestSource('linux-x64'))"
      assert_match %r{\Ahttps://github\.com/ovis-sh/ovis/releases/download/remote-v\d+/manifest\.json$},
                   shell_output("#{formula_opt_bin("bun")}/bun -e \"#{script}\"")
    end

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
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
