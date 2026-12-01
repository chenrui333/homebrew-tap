class Termide < Formula
  desc "Cross-platform terminal-based IDE, file manager, and virtual terminal"
  homepage "https://termide.github.io"
  url "https://github.com/termide/termide.git",
      tag:      "0.51.0",
      revision: "3a176eadf408b7fbfd71fe61fc42918cb2cc1b0b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fd35253f54ae00bcdb99d89f43adedc393e8b3fede8853fa2a121aeec22b3361"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b55630307dd08829505047bd98a09dbebb93b32a8c3916fb1101519305f246ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5a260368b1e8876b880d7f8ef5f7fdb19f52cb90fd6c6d9d6379810f869b5dab"
    sha256 cellar: :any,                 arm64_linux:   "1cbab8518074a9ea0f2817631e75adbfc773adc22030cb76182009980dce3623"
    sha256 cellar: :any,                 x86_64_linux:  "84ec3b4fff2a0980a6a376e55021647ce90881a1911f9661aea1ca998c7aac30"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@3"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/termide --version")

    output = shell_output("#{bin}/termide --config #{testpath}/missing.toml --diagnostics 2>&1", 1)
    assert_match "load: config file not found", output
    assert_match "One or more checks failed", output
  end
end
