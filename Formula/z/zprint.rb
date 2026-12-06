class Zprint < Formula
  desc "Formatter for Clojure source code and s-expressions"
  homepage "https://github.com/kkinnear/zprint"
  url "https://github.com/kkinnear/zprint/archive/refs/tags/1.3.0.tar.gz"
  sha256 "435203bb284b0b0357421c8c7062e069a1c8a8e66c0953868276ac4b32585e5f"
  license "MIT"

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
