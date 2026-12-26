class Lumon < Formula
  desc "Terminal game that simulates macrodata refinement from Severance"
  homepage "https://github.com/terminaltrove/lumon"
  url "https://github.com/terminaltrove/lumon/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "de870cea693630bf986e51ada79b4026afa9de179a70fc22cced4e5681245945"
  license "MIT"
  head "https://github.com/terminaltrove/lumon.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "778cad083f25a92c9c74e4d7f64bb3c4dbb3a88a308c9de6529ad8676935dd2e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "70389ecf3945206183b286e61d6bd2b151cae0ee716a5aabcbe787a63cfca9da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "70389ecf3945206183b286e61d6bd2b151cae0ee716a5aabcbe787a63cfca9da"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5999513509dbf732171a2f8ff6752e82623c9ef20ba6afd53cc6a61534eb6c46"
    sha256 cellar: :any,                 x86_64_linux:  "fc78e9368358619fc7d12a32f2d36bf781fe0fa540cc1e2e77e7318945437f1c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/lumon"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lumon --version")
    assert_match 'no theme "brew"', shell_output("#{bin}/lumon --theme brew 2>&1", 2)

    # Record a coding agent session the way the bundled plugins do.
    hook = "#{bin}/lumon --agent-status agents --agent-hook"
    event = '{"session_id": "brew", "cwd": "/work/demo"}'
    status = testpath/"agents/brew.status"
    pipe_output("#{hook} prompt", event, 0)
    record = JSON.parse(status.read)
    assert_equal "working", record["state"]
    assert_equal "demo", record["project"]

    pipe_output("#{hook} stop", event, 0)
    assert_equal "done", JSON.parse(status.read)["state"]
  end
end
