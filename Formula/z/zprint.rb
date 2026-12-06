class Zprint < Formula
  desc "Formatter for Clojure source code and s-expressions"
  homepage "https://github.com/kkinnear/zprint"
  url "https://github.com/kkinnear/zprint/archive/refs/tags/1.3.0.tar.gz"
  sha256 "435203bb284b0b0357421c8c7062e069a1c8a8e66c0953868276ac4b32585e5f"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5cb0535d4482c965f9398fa7131d86b212cf991555741ef6db99d7773f5925ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "17e5dce3287e6c659184844e612eb501f64d6c1660fc9f5b8732822df2cab568"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7627e8916b1ad7d0ebe4d80c3211d308dd06435fe9bf41c031d78c70f52ef1b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "411e0ab9a4135223409a66ea28e76e37086d354868515dea12503dd1f822d086"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "730e5f6a8b9c823d4101f1f5d37d1168370f79842ebd626b37cb91c7ac111d3b"
  end

  depends_on "leiningen" => :build
  depends_on "openjdk"

  deny_network_access!

  def fetch
    system "lein", "with-profile", "+uberjar", "deps"
  end

  def install
    ENV["LEIN_OFFLINE"] = "1"
    system "lein", "uberjar"
    libexec.install "target/zprint-filter-#{version}" => "zprint.jar"
    bin.write_jar_script libexec/"zprint.jar", "zprint"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zprint --version 2>&1")
    assert_equal "(+ 1 2)", pipe_output("#{bin}/zprint --default", "(+   1    2)\n", 0).chomp
  end
end
