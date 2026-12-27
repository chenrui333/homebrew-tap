class Jsmin < Formula
  desc "Minify JavaScript code"
  homepage "https://www.crockford.com/javascript/jsmin.html"
  url "https://github.com/douglascrockford/JSMin/archive/75b6cccf623e2674443e1d2f460103cfd41b5f7e.tar.gz"
  version "2026-03-03"
  sha256 "2382488187e70ebb57cd2ac5b33ffa7f6d3195a9e9ea77039702317b182df2c7"
  license "JSON"

  # The GitHub repository doesn't contain any tags, so we have to check the
  # date in the comment at the top of the `jsmin.c` file.
  livecheck do
    url "https://raw.githubusercontent.com/douglascrockford/JSMin/master/jsmin.c"
    regex(/jsmin\.c\s*(\d{4}-\d{1,2}-\d{1,2})/im)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7277239574488c7a2e3481d9b7c250f1a7140c7fb3d7c9f1a564d0cd1f6f6ee7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d7554cdb62ba799e8b2b7b9c31e6bcfc8742056b4fc6ad2aa3777468cf77d775"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "eae464d3050a58eabeb418f9eaec87fbc79be33eef7de0e1511abe32fb7d551f"
    sha256 cellar: :any,                 arm64_linux:   "666538204c11fded38e62c02f131ee4a1918b6f2072074e030f1dbcdeac63582"
    sha256 cellar: :any,                 x86_64_linux:  "a49ddcdf7ea31ecedec66513e1ab88735acbc377c8f7520abed0616e2e14fef8"
  end

  deny_network_access!

  def install
    system ENV.cc, "jsmin.c", "-o", "jsmin"
    bin.install "jsmin"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace with a version assertion when available.
    assert_equal "\nvar i=0;", pipe_output(bin/"jsmin", "var i = 0; // comment")
    assert_equal "\nvar url=\"http://example.test\";",
                 pipe_output(bin/"jsmin", 'var url = "http://example.test";')
  end
end
