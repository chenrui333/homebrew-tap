class MardiGras < Formula
  desc "Terminal UI for Beads issue tracking"
  homepage "https://github.com/quietpublish/mardi-gras"
  url "https://github.com/quietpublish/mardi-gras/archive/refs/tags/v0.37.0.tar.gz"
  sha256 "143f3342ff116970bba4a431fc7d9664393e0a21e5455f6d011510a989b4d9ff"
  license "MIT"
  head "https://github.com/quietpublish/mardi-gras.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f41622d8b70daf4b0d4c7843e68ee43fcfab4ed1112cc6e8ef4676ef083de9b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "869e8d507347c4146ccbd48b0a71272c7bd5eb933e7a43f61f6a1dcbec40c01d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "869e8d507347c4146ccbd48b0a71272c7bd5eb933e7a43f61f6a1dcbec40c01d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ee52351e73d9cb927246d4d5f28289d6d19393cc00a274b7067880341ddfb7f8"
    sha256 cellar: :any,                 x86_64_linux:  "fe870cc0e6d384788c900b89b54d04792832260099092bd230b783c3e51c88d2"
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
