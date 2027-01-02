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
    manifest_sha256 "4ef04821bfc8482cf3d7334a9b11365fb8ffb2c619f07743d201d0fb08d2369c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "025584c63e2c92d396919bb382c875c4486598f5d28fdfa89f9f07168e5c7199"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ffd209a89d2899047283bacd8a6c60cf8c47bf3172a0019fdb8898ed8711590c"
    sha256 cellar: :any,                 arm64_linux:   "632dc1fd57d5907f27b1d911692ef9bf2b06bf5f64bdaa3e16a30f1e0aacf58f"
    sha256 cellar: :any,                 x86_64_linux:  "3ccb2a8986e8be3f805b51586c01caceecbea214b10001e3b03599c18176b703"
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
