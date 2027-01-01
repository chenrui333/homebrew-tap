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
    manifest_sha256 "eeb83104a95d886202a2bf38eb16924613ba5b18981d3fc6448d1a89a80098ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "61ad6fe0c98b2ec502d532dd0b0a31771c1a58dd492a963e08de8ae0a04b3b59"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "468b0f13ba70d011a96b50cca2e5fd75b62e6f77994d91f56cb11743a3fd9cf5"
    sha256 cellar: :any,                 arm64_linux:   "07c5feedbe59102df5cca64c8935d286ef7133eadc9fbb926dfade6e777422ba"
    sha256 cellar: :any,                 x86_64_linux:  "e0c6bef8c3fef2efe270b569b3fff7b2907c99afc8db91c50a0c1ec4553abd54"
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
