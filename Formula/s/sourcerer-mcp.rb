class SourcererMcp < Formula
  desc "MCP for semantic code search & navigation that reduces token waste"
  homepage "https://github.com/st3v3nmw/sourcerer-mcp"
  url "https://github.com/st3v3nmw/sourcerer-mcp/archive/refs/tags/v0.5.5.tar.gz"
  sha256 "f63dbacaa0ad4a6b2e42f9df2454830234d86deac689d2f5784945120cb7740c"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    manifest_sha256 "4c12fd41041d0504bac6cda97b7951ceb701364f4dba126cff6dcb97fb6f6927"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "90cecb54e0976107ac155ed8666b397f9a6d351fd865a3b17ad1d20464b80552"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d2b1cf6351b2ba6062ee5f90e5069d62f88e6432c9eedc5766b9758c88b6d68b"
    sha256 cellar: :any,                 arm64_linux:   "5acfb4543535f4fe300ee63e3c3f6c3ad41ce0c63caf82614af2a5e0fa36c95a"
    sha256 cellar: :any,                 x86_64_linux:  "114901c90d495d49ca02e19107fc8a8e9fb0a54642a48ec4bd57e75f6d7ab445"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # go-tree-sitter requires cgo; Homebrew enables it by default except on Linux ARM.
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "go", "build", *std_go_args(ldflags: "-s -w", output: bin/"sourcerer"), "./cmd/sourcerer"
  end

  test do
    ENV["OPENAI_API_KEY"] = "test"
    ENV["SOURCERER_WORKSPACE_ROOT"] = testpath

    pid = spawn bin/"sourcerer"
    sleep 1
    assert_path_exists testpath/".sourcerer/db"
  ensure
    Process.kill("TERM", pid)
    Process.wait(pid)
  end
end
