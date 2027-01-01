class Ztl < Formula
  desc "Terminal tool for visually comparing time zones"
  homepage "https://github.com/findyourexit/zonetimeline-tui"
  url "https://github.com/findyourexit/zonetimeline-tui/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "8f681bd7d7964cb575bddc6bd0e79bceac37f057326ed88f71bb041f14d7a1dd"
  license all_of: [
    "MIT",
    "CC-BY-4.0", # city data from GeoNames
    "ODbL-1.0", # time zone borders from OpenStreetMap
  ]
  head "https://github.com/findyourexit/zonetimeline-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "667a3b7499b061acecf15637746e83d829c58db32cc930f8bb0aaa304952c0c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8da4ad22fd8e6f8c2f179b896f56625b74982fea09ce6cc74bc34ce68fa7017f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "51cd010c87df7986fbc7a3dd43b33d97fe9a0d12579c8ce0cb5524e38a39f9cd"
    sha256 cellar: :any,                 arm64_linux:   "7537cbd09676daf5cd3a049282070b28768d43b4be7b92bbfa14c77c9fd1722b"
    sha256 cellar: :any,                 x86_64_linux:  "6386ed00e9412f52bbbd668719e6fd1bd6e0ebed3161aaf3ff74803a3b38efde"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ztl --version")

    # Fixed offsets avoid dependence on the current UTC date or daylight saving time.
    output = shell_output("#{bin}/ztl --plain --zones UTC+5:30,UTC-4 --time 07:30 --nhours 4")
    assert_match(/^UTC\+5:30:\s+\d{4}-\d{2}-\d{2} 13:00:00$/, output)
    assert_match(/^UTC-4:\s+\d{4}-\d{2}-\d{2} 03:30:00$/, output)

    output = shell_output("#{bin}/ztl --plain --zone Mars/Olympus 2>&1", 1)
    assert_match "unknown place or timezone: Mars/Olympus", output
  end
end
