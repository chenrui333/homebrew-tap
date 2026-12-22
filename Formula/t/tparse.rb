class Tparse < Formula
  desc "Tool for summarizing go test output. Pipe friendly. CI/CD friendly"
  homepage "https://github.com/mfridman/tparse"
  url "https://github.com/mfridman/tparse/archive/refs/tags/v0.20.1.tar.gz"
  sha256 "e5a103c805c9d4cc08124166fa5e5ab7a8065bf064d71d943371e6e313440333"
  license "MIT"
  head "https://github.com/mfridman/tparse.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d79484ad34f96501c88194cce2eb387cc482e28e7c8ce899b3a1312cb56980a4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3f83c6c175585c2ec53314310469b3b4cfbf066d6c143c3a9f350d5137ca29ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3f83c6c175585c2ec53314310469b3b4cfbf066d6c143c3a9f350d5137ca29ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4a7d7951cccdee2ac8ba44143ceb32722e8dcc494a05cefd81abfebaa5a3e57e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "790ff1efda8f46e4b1be145815e5578e5c9337f40ac474a2facec69f65be004f"
  end

  depends_on "go" => [:build, :test]

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    # TODO: need to fix version output
    system bin/"tparse", "--version"

    (testpath/"go.mod").write <<~GO
      module example.com/tparsetest
      go 1.25
    GO

    (testpath/"a_test.go").write <<~GO
      package tparsetest
      import "testing"
      func TestExample(t *testing.T) {}
    GO

    json_output = shell_output("go test -json ./...")
    output = pipe_output("#{bin}/tparse -all -nocolor -format markdown", json_output)
    assert_match "|  PASS  |  0.00   | TestExample |", output
  end
end
