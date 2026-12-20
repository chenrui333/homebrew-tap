class Aven < Formula
  desc "Local-first task manager for power users and agents"
  homepage "https://github.com/raine/aven"
  url "https://github.com/raine/aven/archive/refs/tags/v0.1.57.tar.gz"
  sha256 "42858f713aff2e50a2479f9b05c76461a519cd932a4c3df5c416f492c151d6b8"
  license "MIT"
  head "https://github.com/raine/aven.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a337d57de12ebad44063d2ea7642a940113f06921ed031d53d97eb4ef315b0be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "41dbca3bd44b162814c4b444138eeeed0d3b69d09038302c34e6f46318566522"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bcc9eb43aae292fcde63fd0d4409870bc954a331aae0d5933a3194bf66bc613b"
    sha256 cellar: :any,                 arm64_linux:   "ca1e50785ac20d620360c962804757f0c7d3392fdce6e32ccc1c4a2d765d8252"
    sha256 cellar: :any,                 x86_64_linux:  "ee81050bf3cb08a4e42d6572dada26ec4288c0d916277eaf434b8f030c772e81"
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
