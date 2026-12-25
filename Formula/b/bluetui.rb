class Bluetui < Formula
  desc "TUI for managing Bluetooth devices"
  homepage "https://github.com/pythops/bluetui"
  url "https://github.com/pythops/bluetui/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "3257bb52ea75eb7e319e06105c356139388165a5b16db9ce2c560148448a96bd"
  license "GPL-3.0-only"
  head "https://github.com/pythops/bluetui.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "10460bda018f07ac0a9ce0d26cdd7263da681baae8fc415e54c236c98b806e9a"
    sha256 cellar: :any, arm64_linux:  "24d87d7d4f0fc947d40a240763fb8b51e6f422099af2065f20d0100b97b9f85f"
    sha256 cellar: :any, x86_64_linux: "9825ed46ec04752b3c25edb94e737f120d13509ec07f5c952095b79fd78f039d"
  end

  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bluetui --version")

    (testpath/"config.toml").write "width = \"huge\"\n"
    output = shell_output("#{bin}/bluetui --config config.toml 2>&1", 1)
    assert_match 'expected the string "auto" or a positive integer', output
    refute_match "panicked", output
  end
end
