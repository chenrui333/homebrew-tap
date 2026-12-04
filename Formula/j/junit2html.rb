class Junit2html < Formula
  desc "Convert junit.xml into gorgeous HTML reports"
  homepage "https://github.com/kitproj/junit2html"
  url "https://github.com/kitproj/junit2html/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "a9940e248731f63665bb49f5d7b4ca32e612ccb396dc0d78a2515ab388bf0be9"
  license "MIT"
  revision 1
  head "https://github.com/kitproj/junit2html.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "00f0677a431a8a36e556c4f8340efd8d7def083fd34ffcab1efc95a69a41997c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1d4db5c9f986b52209dd8ace613a58408b8a8c36a3a298771189aa945f450835"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1d4db5c9f986b52209dd8ace613a58408b8a8c36a3a298771189aa945f450835"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d336a961d3aa5e3a04f3eaa98264204dd0cc802b2eb4e2313c63acd9de2f0830"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "02c2f5e562ee5b8da02172276ddc8edceb8f857fa00037b5911746a46e4d70b2"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    junit_xml = <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <testsuites>
        <testsuite tests="2" failures="1" time="0.010" name="brew">
          <testcase classname="demo" name="TestPass" time="0.000"></testcase>
          <testcase classname="demo" name="TestFail" time="0.000">
            <failure message="Failed" type="">boom</failure>
          </testcase>
        </testsuite>
      </testsuites>
    XML

    output = pipe_output(bin/"junit2html", junit_xml, 0)
    assert_match "<p>1 of 2 tests failed</p>", output
    assert_match "<div class='failed' id='brew.demo.TestFail'>", output
    assert_match "<div class='content'>boom</div>", output
    assert_match "<div class='passed' id='brew.demo.TestPass'>", output
  end
end
