class Termide < Formula
  desc "Cross-platform terminal-based IDE, file manager, and virtual terminal"
  homepage "https://termide.github.io"
  url "https://github.com/termide/termide.git",
      tag:      "0.52.1",
      revision: "29dd09b088e5f52aba3a8780fd3be6b8abee5871"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d34a26498a29668338a573507b8f533ca9c9daf143435feafc83cdf5ae0a4665"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0a5a725641acdbcc77bae38b67870cf0f32e0c37760797c1b378e73d7bc52773"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7dd0004984e63711810288dab7d5d690d2b7836cb0a2affb9d5e72890d376ccf"
    sha256 cellar: :any,                 arm64_linux:   "c4e9c919b1082ae96d2929bc43a8a711a861de31118107e4e79837f28d2ae9e2"
    sha256 cellar: :any,                 x86_64_linux:  "483a7c208b446a90a79e5bc100371f2bd2776e565ad73a49a26c2ee4f76db0dd"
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
