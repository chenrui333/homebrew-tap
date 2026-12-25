class Lumon < Formula
  desc "Terminal game that simulates macrodata refinement from Severance"
  homepage "https://github.com/terminaltrove/lumon"
  url "https://github.com/terminaltrove/lumon/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "de870cea693630bf986e51ada79b4026afa9de179a70fc22cced4e5681245945"
  license "MIT"
  head "https://github.com/terminaltrove/lumon.git", branch: "master"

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
