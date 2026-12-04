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
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "885b89ad42a6a91c0f8137bcca7e088de4c9928703368b4266e2611d957841a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "885b89ad42a6a91c0f8137bcca7e088de4c9928703368b4266e2611d957841a4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "54596acda8a2efb1c7d9b5c1005237d530fdfb8dc9453079140e3732418f0d11"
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
