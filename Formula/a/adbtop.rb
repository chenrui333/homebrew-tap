class Adbtop < Formula
  desc "Monitor Android app performance over ADB from the terminal"
  homepage "https://github.com/aabolfazl/adbtop"
  url "https://github.com/aabolfazl/adbtop/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "4a5d0ca5af414c4401b6c7b7d32593d2b049ab235572f455dc25d2d0e55f341d"
  license "MIT"
  head "https://github.com/aabolfazl/adbtop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "46efd68a202a22191964fca0fed0bafde26c0b5692f9687f5be0ab10ea724bd6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f53c33e3f63cc1e29cf3a84a4964aaa0fc0712eafb6cb9d0fa54fa6ece7371ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2edd5a7c4124ab211479c249f6c87852987f80312dc8886aaeedc2596e4d3839"
    sha256 cellar: :any,                 arm64_linux:   "2308003e5fde3c2b29eabce0a16acfb7b98b2e3ebc4f53ae76015f32a7869b04"
    sha256 cellar: :any,                 x86_64_linux:  "292a185d4fa84effd929690629f8d6bb8dc4a00c4b50bf079180a3f9573dac0a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  def caveats
    <<~EOS
      Install Android SDK Platform-Tools and put adb on your PATH.
      For optional network capture, use `adbtop agent install --apk FILE`
      with the matching capture agent APK. The APK is not bundled.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/adbtop --version")
    assert_match "Tokyo Night", shell_output("#{bin}/adbtop themes")
  end
end
