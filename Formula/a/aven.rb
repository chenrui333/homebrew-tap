class Aven < Formula
  desc "Local-first task manager for power users and agents"
  homepage "https://github.com/raine/aven"
  url "https://github.com/raine/aven/archive/refs/tags/v0.1.62.tar.gz"
  sha256 "f32c37d53b65f6b9b06e0c55f87ac45c155c0c34fe0b90f32f7f06c52458b277"
  license "MIT"
  head "https://github.com/raine/aven.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "356d950c308a2d36d22cf9d061d01546f6c87a55934ea0465ef1a7fce58e7049"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "07fc3e1f93bb6be0c4173d6b7f0e39ac4e7b257d166f7d172939b6f201c3d0a2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "41356d46588b2f676a01055cfad3535a4e63a33cc242075a8bb6bf39e833d337"
    sha256 cellar: :any,                 arm64_linux:   "dd96baa2f10923331fd2ed3919621dce1c093e0a8beeb20af7b91c4bdf4561d5"
    sha256 cellar: :any,                 x86_64_linux:  "97bf94a43bb1376fd275c5acc5da6180216982e8376544b16847f36a9d0c0189"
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
