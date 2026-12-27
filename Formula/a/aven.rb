class Aven < Formula
  desc "Local-first task manager for power users and agents"
  homepage "https://github.com/raine/aven"
  url "https://github.com/raine/aven/archive/refs/tags/v0.1.59.tar.gz"
  sha256 "53244e32fd13d04a5c1aba6a1cecdbb45229c633a839762811fdb1bbd73006f4"
  license "MIT"
  head "https://github.com/raine/aven.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "84d0cd76797253b3d87ab9b52a013382bc407a61d2cad14184cf2a27a92859ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cf095bd847351361c98601df3d12562651f4a22d8dcc86fe94f69903e64454d5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "feb8428304f340e66e4498053f8ca76d0d08fe0d1b0bc64670d618987d295430"
    sha256 cellar: :any,                 arm64_linux:   "5b5de29a3894ca2f2fa59f3bbd7f8602ceed9c0782e8895bad0b68e57e76ebbd"
    sha256 cellar: :any,                 x86_64_linux:  "278d279211dfa003c2da774d231e66a06ecf6cb9373b8aab29212243bd1fbf61"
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
