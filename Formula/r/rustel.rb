class Rustel < Formula
  desc "Terminal live coding studio for the Strudel music pattern language"
  homepage "https://github.com/tzfm/rustel"
  url "https://github.com/tzfm/rustel/archive/refs/tags/v0.1.12.tar.gz"
  sha256 "73428b1e3bb464eadff262dcf903847e3ee3a6d934d27ac1c17358080822d42c"
  license "AGPL-3.0-or-later"
  head "https://github.com/tzfm/rustel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "05022424c40a91aad49f1c5eaa30be05e979e2da05eb2369cf931047fc518da1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b68ba9dd70df95499e12487910374ded2a3dc0ec011f006494864d2947c03c10"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ed2761eb0b07070725eebddff58dfeec1ba2d3b32f2e2149c55e94da752b944a"
    sha256 cellar: :any,                 arm64_linux:   "bcc161dd08188a622bda9911431948f5627d4bd57afc5d1cb67e0a58f933c79d"
    sha256 cellar: :any,                 x86_64_linux:  "5fe8759eeb3d2c52ba5ef6b3b6a13727a74a7656e8840d8e5a8168193e49016e"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "dbus"
    depends_on "systemd" # for libudev
  end

  on_intel do
    depends_on "nasm" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"rustel", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rustel --version")

    output = shell_output("#{bin}/rustel query -e 'note(\"c e\")' --end 1/1 --json")
    assert_equal %w[c e], JSON.parse(output).fetch("haps").map { |hap| hap.fetch("value").fetch("note") }
  end
end
