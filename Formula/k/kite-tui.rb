class KiteTui < Formula
  desc "Terminal reader for Kagi News"
  homepage "https://github.com/KernelFreeze/kite-tui"
  url "https://github.com/KernelFreeze/kite-tui/archive/refs/tags/0.1.2.tar.gz"
  sha256 "da94f7a5876361c37dc827d20579686ead2f7e0cea4cd21b50cb3f64e7596386"
  license "MIT"
  head "https://github.com/KernelFreeze/kite-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "33d60c9bb6a4c32a635762878dcb2215403aaf5d758fe12866bd874a2593494a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fbde3e69728c0284a52c8d4c992cacb6cc1412c385d61c1fe87f476a8eee2a7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7237906cc85562081900b42e651a7879b19f4a3b726d837a4694147d98d13793"
    sha256 cellar: :any,                 arm64_linux:   "ea93ea6ce8778f686a322349c02abb88cf9605a79f246b5ff9533bc5c12ec8a2"
    sha256 cellar: :any,                 x86_64_linux:  "1ecae76a933f3b0fd56cf87f535128fa39f7ed48f6becfbc3622ee087bdd2bc1"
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
    assert_match "kite #{version}", shell_output("#{bin}/kite-tui --version")
    output = shell_output("#{bin}/kite-tui --not-a-real-option 2>&1", 2)
    assert_match "not-a-real-option", output
  end
end
