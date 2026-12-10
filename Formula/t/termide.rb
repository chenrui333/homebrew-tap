class Termide < Formula
  desc "Cross-platform terminal-based IDE, file manager, and virtual terminal"
  homepage "https://termide.github.io"
  url "https://github.com/termide/termide.git",
      tag:      "0.52.0",
      revision: "20d976d09d43421a2130c0e2d1d751aae9f238d3"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c4a083d2c18f4edbf69eb981175af6ad5cdaec15c47f68ec79920b6a035110ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9d042484d9767eaf74f4ff0cf62be9caa71d0ac335fd3cf4623e76d265f784e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0c7f0d154ad84120e1becd556e3094ebc0ca9dacb6addfa593b7b8ed5639e5d3"
    sha256 cellar: :any,                 arm64_linux:   "b0a9af31c96c386d3d42c479f8a25737c9f475ca30b941ad0bd188d7a288e064"
    sha256 cellar: :any,                 x86_64_linux:  "8fe4bb7c1d46f00a6dd3c33f6b0e098fce6041f94753ce29cab32ede161bd9b7"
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
