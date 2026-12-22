class Aven < Formula
  desc "Local-first task manager for power users and agents"
  homepage "https://github.com/raine/aven"
  url "https://github.com/raine/aven/archive/refs/tags/v0.1.58.tar.gz"
  sha256 "84d8c16bfdf4cb5a0ac90f4dd92fa185105f306cf7f9c43fc84c2eafc8f8b58b"
  license "MIT"
  head "https://github.com/raine/aven.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e37f69ee999a80a1fc2766abd9d9317bd14fec8bce51efa791b26a56b6de156f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a5e8f7e2cf99812bc42363446efce00bf2addd765409588f75947953f74d10e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1d2854773119edbaaa2720c0cedb5f302242af397188159a62645c7e535fd220"
    sha256 cellar: :any,                 arm64_linux:   "23bb56e055e55cb23e68757310dca2eb8dceb7e5b3d9f7fad74e061682d084a1"
    sha256 cellar: :any,                 x86_64_linux:  "c263e2cd6d4b7480ac332f39d036fc24a1406b07d05b595e2b82fb68ada50749"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    pkgshare.install "skills"
    generate_completions_from_executable(bin/"aven", "completions")
  end

  service do
    run [opt_bin/"aven", "daemon"]
    keep_alive true
    log_path var/"log/aven.log"
    error_log_path var/"log/aven.log"
  end

  test do
    require "json"

    assert_match version.to_s, shell_output("#{bin}/aven --version")
    system "git", "init", "--quiet"
    database = testpath/"tasks.sqlite"
    system bin/"aven", "--db", database, "add", "Homebrew task", "--priority", "high"
    tasks = JSON.parse(shell_output("#{bin}/aven --db #{database} list --all-projects --json"))
    task = tasks.find { |item| item.fetch("title") == "Homebrew task" }
    assert_equal "high", task.fetch("priority")
    system bin/"aven", "--db", database, "edit", task.fetch("ref"), "--status", "done"
    completed = JSON.parse(shell_output("#{bin}/aven --db #{database} show #{task.fetch("ref")} --json"))
    assert_equal "done", completed.fetch("status")
    assert_path_exists database
  end
end
