class Budgetclaw < Formula
  desc "Local spend monitor for Claude Code"
  homepage "https://github.com/RoninForge/budgetclaw"
  url "https://github.com/RoninForge/budgetclaw/archive/refs/tags/v1.7.147.tar.gz"
  sha256 "2f42045999b5117364bd4a00d42a6f340d69a66ecf4930deb5386ebaadae1375"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c1e0720057515bb65b78d7440d61be808fd144e8658235f1443733fcb6313e34"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "eb6380ff5ef32061945de9973cdbec2fb4f7a76704f66f2337f24fb5368ea59e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "661e501a4bdc4140fa821cdab6ad5a55d8eca716118d31fb25dc5b0bac036942"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0bbd36cc6883a14b51134754eeaf4232563ba0a7059c4a5bea0ff8375e38230a"
    sha256 cellar: :any,                 x86_64_linux:  "8623acf3d0f271adafabf4828e8d5f45772dbbd919f266c8d0f566a421f6771d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/RoninForge/budgetclaw/internal/version.version=#{version}
      -X github.com/RoninForge/budgetclaw/internal/version.commit=HEAD
      -X github.com/RoninForge/budgetclaw/internal/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/budgetclaw"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/budgetclaw version")
    assert_match "No activity tracked yet", shell_output("#{bin}/budgetclaw status")
  end
end
