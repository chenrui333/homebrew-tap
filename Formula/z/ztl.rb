class Ztl < Formula
  desc "Terminal tool for visually comparing time zones"
  homepage "https://github.com/findyourexit/zonetimeline-tui"
  url "https://github.com/findyourexit/zonetimeline-tui/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "6f75e9ba20f89e46b16ffd1354694ac72b3ac5d30c172442e59597f06f18fec8"
  license all_of: [
    "MIT",
    "CC-BY-4.0", # city data from GeoNames
    "ODbL-1.0", # time zone borders from OpenStreetMap
  ]
  head "https://github.com/findyourexit/zonetimeline-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "523a5dbbbd654f6d76c38bb62a6604ae01b1ac9758ca3b7e063aa3a79cc9c2ca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d6604259563aad8055cc80c227d3bf9a12ce2b2ebabd2e3086cd8328dc1f8da7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7c044aec25bda8abeb3bdb94e2916519a26b2d02dba1ca00c6d465b8a0af2fca"
    sha256 cellar: :any,                 arm64_linux:   "a2b5326f82d783f1fce8021c3514e09bbcd8e3c4c9c41f02127acb93c641bea4"
    sha256 cellar: :any,                 x86_64_linux:  "19bbc842b82a1aeeb99bdf63d54ef660ee673148990c070cd10491f67d3116c6"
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
