class Cy < Formula
  desc "Time traveling terminal multiplexer"
  homepage "https://cfoust.github.io/cy/"
  url "https://github.com/cfoust/cy/archive/refs/tags/v1.12.1.tar.gz"
  sha256 "07699ed93e3ae630f258459aa4262335274b8ef3cdd8e68c05d028e9d0b65f52"
  license "MIT"
  head "https://github.com/cfoust/cy.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "405c6bad05112ecbcf468987f4600e0d3289a17d6cfc10360f7522b421157c33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d9b4c2728e6fee10b71460df3374902251314cfe88c84e585e50585bf5ecf866"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "30547d3204896f222450bed175c3d7bba4f4ebe4b6351509350c41d6076b316c"
    sha256 cellar: :any,                 arm64_linux:   "97acb8f9eea299ee1c3bcda79a3c1ea866712b71b832a070d4d181c79eb36fe3"
    sha256 cellar: :any,                 x86_64_linux:  "b40a1442d5b6ea198ec565efe8c77e7d31a63ef042d2116303cc802848a98c39"
  end

  depends_on "go" => :build

  deny_network_access!

  # Upstream vendors its patched Go modules, so there is nothing to fetch.
  def install
    # The embedded Janet interpreter needs cgo.
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    pkg = "github.com/cfoust/cy/pkg/version"
    ldflags = %W[
      -X #{pkg}.Version=#{version}
      -X #{pkg}.GitCommit=#{tap.user}
      -X #{pkg}.BuildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/cy"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cy --version")

    (testpath/"brew_test.janet").write <<~JANET
      (test-no-context "expands the home directory"
        (assert (= (string (os/getenv "HOME") "/brew") (path/expand "~/brew"))))

      (test-no-context "reports failures"
        (error "expected failure"))
    JANET
    output = shell_output("#{bin}/cy test brew_test.janet 2>&1", 1)
    assert_match "FAIL 'reports failures'", output
    assert_match "1 test(s) failed", output
  end
end
