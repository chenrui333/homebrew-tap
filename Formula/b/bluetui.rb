class Bluetui < Formula
  desc "TUI for managing Bluetooth devices"
  homepage "https://github.com/pythops/bluetui"
  url "https://github.com/pythops/bluetui/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "3257bb52ea75eb7e319e06105c356139388165a5b16db9ce2c560148448a96bd"
  license "GPL-3.0-only"
  head "https://github.com/pythops/bluetui.git", branch: "master"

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
