class TerminalUse < Formula
  desc "Headless virtual terminal for AI agents"
  homepage "https://github.com/flipbit03/terminal-use"
  url "https://github.com/flipbit03/terminal-use/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "a8e856e61d7dff0b01d4c06c0d8f3e9553c3448be84f02e85c2ca17ed766d3af"
  license "MIT"
  head "https://github.com/flipbit03/terminal-use.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6f9de579c01c032d2cec2f068d97b5c7822e8fde05a4ae8dd83a42aa04377080"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "927e1a0b10e564d10605550de33e893ea5575c5bc9a059fa8bc63d213e59d0b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "06075afa0d9ab2738f6561b4a827ebe97349402817fb3b34f9905faea5ee9445"
    sha256 cellar: :any,                 arm64_linux:   "b0723d2e919d74a9f48dde8b3d1d2c62547eda0bfb129899da8715e074579edb"
    sha256 cellar: :any,                 x86_64_linux:  "2ac9410d88ba9dd0ef777d52182e1b16606b91b74fb0c6e01d9f74690f1008de"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # Match the version stamping done by upstream's release workflow.
    inreplace "Cargo.toml", 'version = "0.0.0"', "version = \"#{version}\""
    inreplace "Cargo.lock", /(name = "terminal-use"\nversion = )"0\.0\.0"/, "\\1\"#{version}\""
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Homebrew owns this executable; retain update checks but never overwrite it.
    inreplace "src/commands/self_cmd.rs", "async fn run_update(args: UpdateArgs) -> Result<()> {", <<~RUST.chomp
      async fn run_update(args: UpdateArgs) -> Result<()> {
          if !args.check {
              anyhow::bail!("Installed with Homebrew; run `brew upgrade terminal-use` to update.");
          }
    RUST
    system "cargo", "install", *std_cargo_args, "--bin", "tu"
  end

  service do
    run [opt_bin/"tu", "daemon", "start"]
    keep_alive true
    log_path var/"log/terminal-use.log"
    error_log_path var/"log/terminal-use.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tu --version")

    ENV["XDG_RUNTIME_DIR"] = testpath.to_s
    socket = testpath/"tu.sock"
    with_test_process bin/"tu", "daemon", "start", [:out, :err] => (testpath/"daemon.log").to_s do |pid|
      100.times do
        break if socket.exist?

        sleep 0.1
      end
      assert_path_exists socket
      system bin/"tu", "run", "--name", "homebrew", "--", "/bin/sh", "-c", "printf homebrew-terminal-fixture"
      system bin/"tu", "wait", "--name", "homebrew", "--text", "homebrew-terminal-fixture"
      assert_match "homebrew-terminal-fixture", shell_output("#{bin}/tu screenshot --name homebrew")

      # `tu daemon stop` waits for the PID to disappear, so reap the daemon concurrently.
      waiter = Process.detach(pid)
      assert_match "Daemon stopped.", shell_output("#{bin}/tu daemon stop")
      assert waiter.join(5), "Daemon did not exit after shutdown"
      assert_predicate waiter.value, :success?
      refute_path_exists socket
    end
  end
end
