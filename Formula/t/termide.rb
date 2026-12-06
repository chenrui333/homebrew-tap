class Termide < Formula
  desc "Cross-platform terminal-based IDE, file manager, and virtual terminal"
  homepage "https://termide.github.io"
  url "https://github.com/termide/termide.git",
      tag:      "0.51.0",
      revision: "3a176eadf408b7fbfd71fe61fc42918cb2cc1b0b"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c746192526dcff272068b983400158d28246088b937adcb8b446d18020de95a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2fa2622cfd56bf2a8ba83861cf96fd44e4f23d72f1cdc806f17c4c47fed7e5e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b44e4b09856af43eab12195c284cd3f478e55dfa2a694521f8044c47610cc9a1"
    sha256 cellar: :any,                 arm64_linux:   "45504dd5eef670e4bcbbcf57977106eb9017fdd1f8aa67425e7ab9dc945c4fa9"
    sha256 cellar: :any,                 x86_64_linux:  "a30c7936cedf0d53eb2a2d3537705db1b5719057fe10215e1cf5d4c66c020693"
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
