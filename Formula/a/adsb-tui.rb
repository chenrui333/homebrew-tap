class AdsbTui < Formula
  desc "Modern terminal user interface for tracking aircraft using ADS-B data"
  homepage "https://github.com/j4v3l/ADS-B_TUI"
  url "https://github.com/j4v3l/ADS-B_TUI/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "0a9bab46674f7199ce2d90c87660a268361a6b000f20dc3fe5ca3387227894f4"
  license :cannot_represent
  head "https://github.com/j4v3l/ADS-B_TUI.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6512a833337afe5beefd5dd5aa03137980ccf94eb949786e0d79b984878aa127"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bd73638efe95d91be5ff545a792c97cd294a72cb35189895197203a53f508699"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "62ecd854c0f3cfe75b0a158e6f9512d8f70ccf7e75c2c38997f9a51d45f9f938"
    sha256 cellar: :any,                 arm64_linux:   "29a95905349668af3fcfebd975d05e9465b51102a59db3b99d8fc1c8dd6d5cd8"
    sha256 cellar: :any,                 x86_64_linux:  "bcd882a0de6ae811e718352d2781482818ab07006b6c08577b6c0e87006da029"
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
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"adsb-tui", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
