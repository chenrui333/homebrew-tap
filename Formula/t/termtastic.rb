class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "1f92a4f400309091647c1557586889a4f78962f2e7ae10debef40ee5edfee61b"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7d24ee775632f2bb7fa0bb8bd3b20f06a57bb94633b09d71e75463742ff6db0f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d4fd515a3825f921bf26701389ba94d0b37d50821fd8fd978cfdd68601255a23"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "22e4de94da8c01ff2204052621dcf90fcf77c4a73feed025495b858316860df6"
    sha256 cellar: :any,                 arm64_linux:   "8189597c00492b4cd92696e5e364fc348f276cd04d7db0377badbb6858981f37"
    sha256 cellar: :any,                 x86_64_linux:  "48f0db45900e5b3582766a6a5f264f24fe2e96184beb62b74d37ece61277532f"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["GIT_REF_TYPE"] = "tag"
    ENV["GIT_REF_NAME"] = "v#{version}"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/termtastic --version")

    # Fail before radio discovery by making the application data directory unwritable.
    (testpath/"blocked").write "not a directory"
    output = shell_output("XDG_DATA_HOME=#{testpath}/blocked #{bin}/termtastic 2>&1", 101)
    assert_match "initializing rolling file appender failed", output
  end
end
