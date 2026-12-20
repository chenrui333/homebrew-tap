class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.8.2.tar.gz"
  sha256 "527760e40a15e56d144a9f526ab69d9e4dc3a286105845b12ad0002e9cac8655"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a3ecc660c90d02155db09abd2e866749df28db26d447f4e01c85c6a5310ad9ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4fb88d2ff9b5bb6da52adc1e89606821353ed0c3a6f71cca8e5f3c5b42b03755"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "72c96e1e02ad19232cd63ab2d4a03846585bed284f9cf397c96e9672c229a1be"
    sha256 cellar: :any,                 arm64_linux:   "33e7f2f8c6ed1ecf60e10a33060f0284b450dc5274fe1b7d9dd93f5e4040cf7a"
    sha256 cellar: :any,                 x86_64_linux:  "6d07a3dd190564a2aa039868f2ec4b74cf741c87bf60d919f33fae3649475f00"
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
