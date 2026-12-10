class Termtastic < Formula
  desc "Meshtastic console client"
  homepage "https://github.com/acelot/termtastic"
  url "https://github.com/acelot/termtastic/archive/refs/tags/v1.5.0.tar.gz"
  sha256 "455bf5efb4b60cb14fedfe9a314ce4cb929dad6aa871cde13cb588402a5628ea"
  license "GPL-3.0-only"
  head "https://github.com/acelot/termtastic.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d08ec9aa47eeac2f4fbfb5da77c723bc33f2873973bb4ceeaaff36955560436b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7d2e15c21cc704b11fce71106338c53ecd8b667c83ade2946730b92e508f978f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4c0dd7b934fb211ee4e37748686ef74028fa1f727fd1dffe8c1bd60efcd9a36f"
    sha256 cellar: :any,                 arm64_linux:   "3d4595fe2235557d798a52dc50a6abcf1f83eae5c2889f50add57a4fa06d9c04"
    sha256 cellar: :any,                 x86_64_linux:  "0a849c379220a95fd216fbe131a232ae604b7b99c5611c8b5d9cadefde73491f"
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
