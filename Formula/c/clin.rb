class Clin < Formula
  desc "Terminal note management application"
  homepage "https://github.com/reekta92/clin-rs"
  url "https://github.com/reekta92/clin-rs/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "1fc5a5ebbfa704ab2df535fec492410c4216878c0934cabc0c416ee73642e552"
  license "GPL-3.0-only"
  head "https://github.com/reekta92/clin-rs.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b8b8b6c121bda61553916729c8bc37939a618178d7c72944aaef78e0491382f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8147394c4675f011d8c0424e6c6eff6fed79951a455329905bfeaaf10e4fb336"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0778daec409c538616533503cb3667adc5e1b3e86cdd01a412e562646c1936f6"
    sha256 cellar: :any,                 arm64_linux:   "c3236f5c978c7427e923d4b58872fcb8f918e367268758ec7d07f3fcbb6408b3"
    sha256 cellar: :any,                 x86_64_linux:  "b30f80d205e347f0f3392f74f551ffe89f80a5482b0163397b65a9ff090d4cca"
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
    assert_match version.to_s, shell_output("#{bin}/clin --version")
    output = shell_output("#{bin}/clin --config #{testpath}/config.toml config path")
    assert_match (testpath/"config.toml").to_s, output
  end
end
