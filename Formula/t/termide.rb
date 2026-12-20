class Termide < Formula
  desc "Cross-platform terminal-based IDE, file manager, and virtual terminal"
  homepage "https://termide.github.io"
  url "https://github.com/termide/termide.git",
      tag:      "0.53.0",
      revision: "eba9b911b887d7b8c06670cc8b1b6d722268d060"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "88fb31fe05fd6713cce76628d962280b7f6de12d79db4d62bb4e30c94262eacb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1d78b4fa2321da9bbbc91330d8a3fc5d587628ef0246c88169d863b9724088c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2d3651a5b939fe89ca28674bef392d52e7c26c14bdfae773f1c1dab0cf32c13c"
    sha256 cellar: :any,                 arm64_linux:   "0a099549268f6863267882a906f863a8a81097e4bd33fd0e39bde6a6a48e799f"
    sha256 cellar: :any,                 x86_64_linux:  "8fd2d9455a7554429e92f0376c457a0cc8eb3bca58f347e2ecedd759466f93dc"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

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
