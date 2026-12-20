class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "3f7837165863392f4374d2c66538135e067defd6d0192631d823f2a60f9f738f"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f6c9afca468b5a35db979d05076ebb9a908ce428e3aa163b78487d87e5f472f3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a59908be677c80f5209197c27ca1def00d1258673202fd7e837417112b6ce064"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2b476e64f3b2edf9f215c9666559bd6e88cd5e72c4d32b658a562cfdb2a07856"
    sha256 cellar: :any,                 arm64_linux:   "11d16d93be260106d0a24c9a74f5239c5873e2f3638702350cefdb23fc3f5c36"
    sha256 cellar: :any,                 x86_64_linux:  "4a7f55d25203068658e12c88aabc3c889accb906e90d8cb2cdb33e094f469626"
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
