class Gistui < Formula
  desc "Terminal interface for GitHub Gists"
  homepage "https://github.com/akunzai/gistui"
  url "https://github.com/akunzai/gistui/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "70f7fb11db11d48f08f1f12cb0cad030dd2318db0f698a3296bab14fb09d40f6"
  license "MIT"
  head "https://github.com/akunzai/gistui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "27143ccd457437b9aa1852c81ec7b1e55d1b915c0c8de724b92358cc1f7ab3be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d0d8376d363c86b37ffba092c49a5e64b72c9a9c350ea34f5704224bb8febe21"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5fe96001a9dcfab09cb70f34872048ff2849ffbe358086654205ccb1b2363742"
    sha256 cellar: :any,                 arm64_linux:   "13b246992dafbf4b3697e5a3433767d703e7602358cb7056bd73c4bbf81b8b88"
    sha256 cellar: :any,                 x86_64_linux:  "70a7f421563b4cbae2f054c619c655d9de94b5706d7d6b312121bb998f9cf415"
  end

  depends_on "rust" => :build
  depends_on "gh"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gistui --version")
    output = shell_output("#{bin}/gistui #{testpath}/missing 2>&1", 1)
    assert_match "path does not exist", output
  end
end
