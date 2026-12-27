class LoomAi < Formula
  desc "Loop engineering for agentic software delivery"
  homepage "https://github.com/valkor-ai/loom"
  url "https://github.com/valkor-ai/loom/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "9c28ceba7e6bbeb12dc340895808730ab771886223e48339aad7089f293065bd"
  license "Apache-2.0"
  head "https://github.com/valkor-ai/loom.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    sha256 cellar: :any,                 arm64_tahoe:   "e3ad1c575e367a52977c615e2e9952e921aeadce4602d1d6abab6f5bd74cbcc6"
    sha256 cellar: :any,                 arm64_sequoia: "e3ad1c575e367a52977c615e2e9952e921aeadce4602d1d6abab6f5bd74cbcc6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d75d69fb628244c6ab1c6a04e546233fa047a37263d1fe6ad182675d63ae85df"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7f97191c9c3f5083a46c2ebd6869c5eee802c959dfbd2c78b70ce4cd1b3980c9"
  end

  depends_on "rust" => :build
  depends_on "uv"

  # `loom-setup install` copies these files into the user's home with their modes, and they must stay writable.
  skip_clean "libexec"

  deny_network_access!

  def fetch
    cd "src/rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    cd "src/rust" do
      %w[mcp-server setup].each do |crate|
        system "cargo", "install", *std_cargo_args(path: crate, root: buildpath/"build")
      end
    end

    arch = Hardware::CPU.intel? ? "x64" : "arm64"
    platform = "#{OS.kernel_name.downcase}-#{arch}"
    ENV["LOOM_SETUP_BINARY_DIR"] = (buildpath/"build/bin").to_s
    system "build/bin/loom-setup", "package-layout", "--output-dir", "package", "--platform", platform
    libexec.install Dir["package/loom-#{version}-#{platform}/*"]
    # Homebrew can rewrite the binaries when it pours a bottle, so do not record their checksums.
    inreplace libexec/"checksums.txt", %r{^\h+  bin/.*\n}, ""

    (bin/"loom-setup").write_env_script libexec/"bin/loom-setup", LOOM_SETUP_PACKAGE_ROOT: opt_libexec
  end

  def caveats
    <<~EOS
      Loom is now an MCP server for coding agents; upstream removed the `loom` command.
      Register it with an agent (codex, claude-code, opencode or all), then create its
      Python runtime. Repeat these steps after each upgrade:
        loom-setup install --agent codex
        uv venv --allow-existing --python 3.12 ~/.loom/runtime/current/python/runtime
        uv pip install --python ~/.loom/runtime/current/python/runtime/bin/python \\
          ~/.loom/runtime/current/python/algorithms
    EOS
  end

  test do
    require "open3"
    require "timeout"

    assert_equal version.to_s, JSON.parse(shell_output("#{bin}/loom-setup --version")).fetch("version")

    ENV["LOOM_HOME"] = testpath/"loom"
    ENV["CODEX_HOME"] = testpath/"codex"
    report = JSON.parse(shell_output("#{bin}/loom-setup install --agent codex"))
    assert_equal ["codex"], report.fetch("agents")
    assert_match "loom-mcp-server", (testpath/"codex/config.toml").read

    request = { jsonrpc: "2.0", id: 1, method: "initialize", params: {
      protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "Homebrew", version: "1.0" }
    } }
    Open3.popen2(testpath/"loom/runtime/current/bin/loom-mcp-server") do |input, output, process|
      input.puts JSON.generate(request)
      response = JSON.parse(Timeout.timeout(30) { output.gets })
      assert_equal "loom-mcp-server", response.dig("result", "serverInfo", "name")
      assert_equal version.to_s, response.dig("result", "serverInfo", "version")
    ensure
      Process.kill("TERM", process.pid) if process.alive?
    end
  end
end
