class Adbtop < Formula
  desc "Monitor Android app performance over ADB from the terminal"
  homepage "https://github.com/aabolfazl/adbtop"
  url "https://github.com/aabolfazl/adbtop/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "f6672b379e5716b2d2a8907fb5aa6a9a78dce6ab2b6e6307dc4cca9c4900520f"
  license "MIT"
  head "https://github.com/aabolfazl/adbtop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e15eeca99ff1d00699fe8dbd5c2062c2c35682212086975275e6291a20058bb3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a1f821bb77945c96f0f4df3133e5c53516eeb9bcc11a1e3c04000e19503eac90"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "49bdad811042c477f014dec2fe9c3ba27a53f155731bc306fad34f6bee84a9e4"
    sha256 cellar: :any,                 arm64_linux:   "92ade6ab379f0bf7d553a85c320f683918e710c1a6b727d7f47d76a2dafe9ccc"
    sha256 cellar: :any,                 x86_64_linux:  "9adeeab59e5b7c22a1fa03c83c52e676e41a8fb6f6ad66408e8b4ac7339ff148"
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
