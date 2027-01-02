class MardiGras < Formula
  desc "Terminal UI for Beads issue tracking"
  homepage "https://github.com/quietpublish/mardi-gras"
  url "https://github.com/quietpublish/mardi-gras/archive/refs/tags/v0.37.2.tar.gz"
  sha256 "f82ee51c87ee5e0cef602f74cda81b296c118b45358e23a280c756d7d50fa5b1"
  license "MIT"
  head "https://github.com/quietpublish/mardi-gras.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "80d37968c0cceabdfc1b1cada16d0e6b7749ca99d3bca0c75ed3535c017ce8ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9d76c2182bc76944e62bf6c5bc4f889f99f79b0fade2fcde105bbbebd61031e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9d76c2182bc76944e62bf6c5bc4f889f99f79b0fade2fcde105bbbebd61031e3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5d6b0073c984f366df9c0af39ddd67060011df2e8ced582a1f1b345db0c10f17"
    sha256 cellar: :any,                 x86_64_linux:  "99681828fbb7f751a7ef17a884c42b44499f862ed755456eeb5fe6d3b0830042"
  end

  depends_on "go" => :build

  conflicts_with "mg", because: "both install `mg` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", output: bin/"mg"), "./cmd/mg"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mg --version")

    (testpath/"issues.jsonl").write <<~JSON
      {"id":"brew-1","title":"Build from source","status":"in_progress","issue_type":"task","priority":2}
      {"id":"brew-2","title":"Verify package","status":"open","issue_type":"task","priority":2}
    JSON
    output = shell_output("#{bin}/mg --path #{testpath}/issues.jsonl --status")
    assert_match "1●", output
    assert_match "1♪", output
  end
end
