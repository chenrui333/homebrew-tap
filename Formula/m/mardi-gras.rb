class MardiGras < Formula
  desc "Terminal UI for Beads issue tracking"
  homepage "https://github.com/quietpublish/mardi-gras"
  url "https://github.com/quietpublish/mardi-gras/archive/refs/tags/v0.37.2.tar.gz"
  sha256 "f82ee51c87ee5e0cef602f74cda81b296c118b45358e23a280c756d7d50fa5b1"
  license "MIT"
  head "https://github.com/quietpublish/mardi-gras.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d62e7b694b966bf2d64dc6eec92bf5e34ade04f4459fc98c70645a3e1ad28daa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "120548e6d00703b25e619ce5c48578bc1948ecb4a9e2900cec923a1404d77791"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "120548e6d00703b25e619ce5c48578bc1948ecb4a9e2900cec923a1404d77791"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "feea55d94816da5eb8536adf2ad7d3e24e866fb7d2659c42081a51ce7b77d1ca"
    sha256 cellar: :any,                 x86_64_linux:  "777bd8177fa7a05d18247d502928ba6b73418b87760977ece272e62de0bce6c3"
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
