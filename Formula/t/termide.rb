class Termide < Formula
  desc "Cross-platform terminal-based IDE, file manager, and virtual terminal"
  homepage "https://termide.github.io"
  url "https://github.com/termide/termide.git",
      tag:      "0.55.0",
      revision: "4a08f7de203796c367785a4679683134a8a529eb"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "43a4c984dba396a19c5ed723fc300459ca6ea1ce360917f67e90a5b026c5c4ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7b2b4a9360a602d42738f5243382ac53cc89f25c9378094a94186c327082eace"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "79f56bf1db0db3cc8b09ea0f82e94d1f8e676b74ec4322028e3499af98a63a50"
    sha256 cellar: :any,                 arm64_linux:   "e3df531285540b04d47121fbf2dda36d248add96558ccecfae58a255eb2e58fa"
    sha256 cellar: :any,                 x86_64_linux:  "40228aaa4b857245a0d3665f0a495eae650885d6785e488332cf81dccc834dbb"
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
