class TerminalUse < Formula
  desc "Headless virtual terminal for AI agents"
  homepage "https://github.com/flipbit03/terminal-use"
  url "https://github.com/flipbit03/terminal-use/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "a8e856e61d7dff0b01d4c06c0d8f3e9553c3448be84f02e85c2ca17ed766d3af"
  license "MIT"
  head "https://github.com/flipbit03/terminal-use.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f7fddcd41c6481fe90618f9350c52c6a632c664421d4a2aa4f569b6279146682"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c3c6757dbc9c29d40431561ebcf08acd1d446dc966d1454be62bf0fbde131fc3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ee3fa7a8a9b6455a9577f390c696a4fe92649570accda12b163f793e50205189"
    sha256 cellar: :any,                 arm64_linux:   "222a29ea24302f4d499dee3cd85b184288986b3812da5fb8b1b0e64f51e80472"
    sha256 cellar: :any,                 x86_64_linux:  "68b0de3c95323951d6d79d8283c4716c030cd5f7b5d8766e4f99078fea66d34b"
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
