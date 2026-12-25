class Cy < Formula
  desc "Time traveling terminal multiplexer"
  homepage "https://cfoust.github.io/cy/"
  url "https://github.com/cfoust/cy/archive/refs/tags/v1.12.1.tar.gz"
  sha256 "07699ed93e3ae630f258459aa4262335274b8ef3cdd8e68c05d028e9d0b65f52"
  license "MIT"
  head "https://github.com/cfoust/cy.git", branch: "main"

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
