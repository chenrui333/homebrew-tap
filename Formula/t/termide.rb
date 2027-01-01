class Termide < Formula
  desc "Cross-platform terminal-based IDE, file manager, and virtual terminal"
  homepage "https://termide.github.io"
  url "https://github.com/termide/termide.git",
      tag:      "0.55.0",
      revision: "4a08f7de203796c367785a4679683134a8a529eb"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0658e027c84fb505085f942a7248f0ed824ec732770ddf06104124b7db656127"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "966d00cfa8a61edc1c218b7b263c6a99c2432b25fb10aa65030d0411552830ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a7afe339b3d9f46b29bb999ef4116b0920071bec6a00208072a6d5ae6db226e4"
    sha256 cellar: :any,                 arm64_linux:   "df5bb82ad903d2ec5e3b1560c879501a6123371b23de595775a4ec41990109d0"
    sha256 cellar: :any,                 x86_64_linux:  "6495a9aa7858ccbae4928037c01cbe171965239170f091a560285518438c1dfb"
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
