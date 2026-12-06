class Myx < Formula
  desc "Terminal Spotify player"
  homepage "https://github.com/HaseebKhalid1507/Myx"
  url "https://github.com/HaseebKhalid1507/Myx/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "6b4b6263d27097c84c0659d21c40b6d7f842d3c39cd722a7f3d2633c3139938f"
  license "MIT"
  revision 1
  head "https://github.com/HaseebKhalid1507/Myx.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d8f6e30d66de5b987ebbe5934d8d493403ad865b1deaec46c4a64034d90720fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9fab1423107fed3a065652924cf087dafbd5cebf1b3a57fb076226b48acc6956"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "391bf479d5f5302bd8c7340cac8fd0e207331e3e8f244697ac7c5ba7e094d7db"
    sha256 cellar: :any,                 arm64_linux:   "a472afc9482644cbb80d07f366305c8220b3fd56c0809539d3162dc68f9849ad"
    sha256 cellar: :any,                 x86_64_linux:  "1bd14e79fd921c6ad106d227054e68404f5e9bf1582e6ee08984c627a961cacb"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # TODO: Upstream does not expose a version command; add a version assertion when available.
    output = shell_output("#{bin}/myx theme get --format invalid 2>&1", 2)
    assert_match 'unknown format "invalid"', output
    assert_match "expected sh, css, hex or json", output
  end
end
