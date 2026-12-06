class GitAi < Formula
  desc "Git extension for tracking AI-generated code in repositories"
  homepage "https://github.com/git-ai-project/git-ai"
  url "https://github.com/git-ai-project/git-ai/archive/refs/tags/v1.7.7.tar.gz"
  sha256 "cde5895fc91cf8cc9f3e8fd90aa7c93ccb84cf76b1e6d529c8e488eb92c74608"
  license "Apache-2.0"
  revision 1
  head "https://github.com/git-ai-project/git-ai.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a243e9a18a174158136c72e5a78f15c8f2963d7895d74310820ce7fa4bafe0f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7bc82270e2c4068e1bf2b2e1f7c6fdbdf6fcbf920c38c76c87eab31e11813aff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1458b89a7ea3aba9861db324b3d0009f2602fb08ae8ed6c28bc1089a15fae4bb"
    sha256 cellar: :any,                 arm64_linux:   "6e75b78145ed6dd9801b5a176549d635cf6c680ea28c5726bdbae478d235232c"
    sha256 cellar: :any,                 x86_64_linux:  "ad0c92feb565da6cb17c6a0a76e4bb484960b057de7e4de2b23b1c75b3d47fe6"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Point upstream's Homebrew candidate at this installation's prefix.
    # Retain its existing executable and git-ai shim-recursion guards.
    inreplace "src/config.rs", '"/opt/homebrew/bin/git"', "\"#{HOMEBREW_PREFIX}/bin/git\""
    ENV["OPENSSL_NO_VENDOR"] = "1"
    system "cargo", "install", *std_cargo_args, "--bin", "git-ai"
    (pkgshare/"skills").install "skills/ask", "skills/git-ai-search", "skills/prompt-analysis"
  end

  service do
    run [opt_bin/"git-ai", "daemon", "run"]
    keep_alive true
    log_path var/"log/git-ai.log"
    error_log_path var/"log/git-ai.log"
  end

  test do
    (testpath/".git-ai/config.json").write <<~JSON
      {"telemetry_oss":"off","disable_version_checks":true,"disable_auto_updates":true}
    JSON
    ENV["_GITAI_INTERNAL_DISABLE_WRAPPER_DAEMON_AUTOSPAWN"] = "1"
    assert_match version.to_s, shell_output("#{bin}/git-ai version")

    system "git", "init", "--quiet"
    (testpath/"example.txt").write "homebrew-attribution-fixture\n"
    system "git", "add", "example.txt"
    system "git", "-c", "user.name=Homebrew Test", "-c", "user.email=brew@example.com",
           "commit", "--quiet", "--author=Homebrew Test <brew@example.com>", "-m", "Initial fixture"
    ENV["GIT_AI_DAEMON_HOME"] = testpath
    ENV["GIT_AI_DAEMON_CONTROL_SOCKET"] = testpath/"control.sock"
    ENV["GIT_AI_DAEMON_TRACE_SOCKET"] = testpath/"trace.sock"
    daemon_pid = spawn bin/"git-ai", "daemon", "run",
                       out: (testpath/"daemon.log").to_s, err: (testpath/"daemon.log").to_s
    100.times do
      break if File.socket?(testpath/"control.sock") && File.socket?(testpath/"trace.sock")

      sleep 0.1
    end
    assert File.socket?(testpath/"control.sock")
    assert File.socket?(testpath/"trace.sock")
    output = shell_output("#{bin}/git-ai blame example.txt")
    assert_match "homebrew-attribution-fixture", output
    assert_match "Homebrew Test", output
  ensure
    if daemon_pid
      Process.kill("TERM", daemon_pid)
      Process.wait(daemon_pid)
    end
  end
end
