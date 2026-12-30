class Amdtop < Formula
  desc "Monitor AMD GPUs, CPUs and NPUs"
  homepage "https://github.com/lhl/amdtop"
  url "https://github.com/lhl/amdtop/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "154f2728c93853545ae4d559394a5697457ad0cb68c67463410bf75934cfba26"
  license "Apache-2.0"
  head "https://github.com/lhl/amdtop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bdee3038f3075cea2fd6616f2eeed266cdb0991c42212ff9bf3f01628f958da2"
    sha256 cellar: :any, arm64_linux:  "71bedc9c891b77c3b939b5dd94392b9a3964c88ee03c910389aade840ff53f7b"
    sha256 cellar: :any, x86_64_linux: "791fadc4229ea79f48656373b3f901fc96538189c185ea237efd7d63ef0774eb"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libdrm"
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/amdtop --version")
    output = shell_output("#{bin}/amdtop --invalid-option 2>&1", 1)
    assert_match "unknown option: --invalid-option", output
  end
end
