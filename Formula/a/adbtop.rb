class Adbtop < Formula
  desc "Monitor Android app performance over ADB from the terminal"
  homepage "https://github.com/aabolfazl/adbtop"
  url "https://github.com/aabolfazl/adbtop/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "5e9bb8536c3f105614b8462b95b5fbe964705ecd582852227bbcd2359c377b6e"
  license "MIT"
  head "https://github.com/aabolfazl/adbtop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bb2596a94850c54905909e5049b2769b9393c4a28b08d130de839fecb2d72ba2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c7baf02ed6e4bd1288fa10ade4d7874a8a00641a65e957a6d6cdc41a932d36ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4e650d356dc13b166fde77e008d364aa1daf94942dd26ebde3a8d4b5515d8e3a"
    sha256 cellar: :any,                 arm64_linux:   "36a782ef3db61441bc7c0bb10682926de2466fa1226019ff616018ec1d7c75b9"
    sha256 cellar: :any,                 x86_64_linux:  "7f6ddfc848f50e8073008d7b4df47135d2a88b578ac21a96b04f6f0eb827cdb7"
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
