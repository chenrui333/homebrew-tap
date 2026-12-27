class McpProbe < Formula
  desc "Debugger and TUI client for MCP servers"
  homepage "https://github.com/conikeec/mcp-probe"
  # The published CLI crate includes Cargo.lock, unlike the GitHub archive.
  url "https://static.crates.io/crates/mcp-cli/mcp-cli-0.3.0.crate"
  sha256 "a53ba3afe902532f3ec580f1b8c3be8acb3fc402afc218917024738ce8470c46"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "007684b4766b3bfd0603d75ee2d7f4f527b08805bacc81bae74dab0e31ca725c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c1b8cad2a0a1de439c0890c958a92657e971c6956f89cf9f13557d521e329ba7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b1ca0acaaed1537a0226f734b7e1aad368f43ba4fafa33e60ec71a1dd6f6cd06"
    sha256 cellar: :any,                 arm64_linux:   "3c8e2c3208226f34eedb42d821e381c29eb950c082945a2d24b124bae8649ebc"
    sha256 cellar: :any,                 x86_64_linux:  "840951499bfae85e95f66f76c2e64bc716b67e784c4f705705eab2fd47e6564c"
  end

  depends_on "rust" => :build

  # The crate leaves out the license file of the repository.
  resource "license" do
    url "https://raw.githubusercontent.com/conikeec/mcp-probe/9cb649c86b2c539dacba4770f9961a9aa4a850f1/LICENSE"
    sha256 "185f028448b95e87c07568cd213da2ed9d40abf74f5eab3f514437b554a5bf01"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    resource("license").stage { prefix.install "LICENSE" }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcp-probe --version")

    system bin/"mcp-probe", "config", "init", "--template", "prod", "--output", "probe.toml"
    assert_match 'type = "http_sse"', (testpath/"probe.toml").read
    assert_match "Configuration is valid", shell_output("#{bin}/mcp-probe config validate probe.toml")

    (testpath/"broken.toml").write "[transport\n"
    output = shell_output("#{bin}/mcp-probe config validate broken.toml 2>&1", 1)
    assert_match "TOML parse error", output
    refute_match "panicked", output
  end
end
