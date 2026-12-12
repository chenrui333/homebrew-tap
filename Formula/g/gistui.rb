class Gistui < Formula
  desc "Terminal interface for GitHub Gists"
  homepage "https://github.com/akunzai/gistui"
  url "https://github.com/akunzai/gistui/archive/refs/tags/v0.25.2.tar.gz"
  sha256 "5c7e42664bdd1f0eea6f56623b4d510443cc2cf50f68c12544867fca8f59fa87"
  license "MIT"
  head "https://github.com/akunzai/gistui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e09d076cbd6b48f600a57e2392f5d03ea9b256896847a514242c9e44b9e054a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "49419b6cea61ffa805b0f90dd28b77d50e8ba854177a0a34da4ca2fa8d393d89"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cc7050e00ecae543fd632422e8dc796d8bf23fe92a093ed80ed69721a614a637"
    sha256 cellar: :any,                 arm64_linux:   "6d9dae2bb8b1e81fe2e2c7daa2924194080a0c2cd0243d9e881496d8233e8937"
    sha256 cellar: :any,                 x86_64_linux:  "73545a425a63f1a6cb1aff0cf3a58a7244f1bbe7b52c86250045b959c0da871e"
  end

  depends_on "rust" => :build
  depends_on "gh"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gistui --version")
    output = shell_output("#{bin}/gistui #{testpath}/missing 2>&1", 1)
    assert_match "path does not exist", output
  end
end
