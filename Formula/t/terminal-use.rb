class TerminalUse < Formula
  desc "Headless virtual terminal for AI agents"
  homepage "https://github.com/flipbit03/terminal-use"
  url "https://github.com/flipbit03/terminal-use/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "581f880e3a5377c28bb2f4e8f1efc73dd14ab6db3d6779b2d72710b012e7936a"
  license "MIT"
  head "https://github.com/flipbit03/terminal-use.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "737bc11344f24c92d98b4961127fa71ce3bbdad17f8b97d6d59dee287e8c88b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "26fd0815fd2bb453cca33bdd2c7ca6997e5b024da13c98c1c41e010b0e8b6de6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5c54c76271d8b903d5afadc45d5979b95018d2e096ae827da6f72a29189e68b4"
    sha256 cellar: :any,                 arm64_linux:   "3d5c4883025725f0504c5d417fbd229e237f103d8b533b85b3344432bd7d1940"
    sha256 cellar: :any,                 x86_64_linux:  "bb111a51ef671da9759ce47736176fe578b297e8652fcd5d17192b6d93eb0478"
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
    daemon_pid = spawn bin/"tu", "daemon", "start", [:out, :err] => (testpath/"daemon.log").to_s
    100.times do
      break if (testpath/"tu.sock").exist?

      sleep 0.1
    end
    assert_path_exists testpath/"tu.sock"
    system bin/"tu", "run", "--name", "homebrew", "--", "/bin/sh", "-c", "printf homebrew-terminal-fixture"
    system bin/"tu", "wait", "--name", "homebrew", "--text", "homebrew-terminal-fixture"
    assert_match "homebrew-terminal-fixture", shell_output("#{bin}/tu screenshot --name homebrew")
  ensure
    if daemon_pid
      system bin/"tu", "daemon", "stop"
      Process.wait(daemon_pid)
    end
  end
end
