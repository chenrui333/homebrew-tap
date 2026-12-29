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
    manifest_sha256 "b128313cefacbbc3d90e37d91958d18fd1f9bbf255e44a148c79aad141d87911"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a82bca544d5562c6c95c27a9e03c94ea2b3a1988bd53b34d5428f7067a7d8908"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "34ed2f71ba50574a3f4fbfb77598fcc59931213a86492df5e998b9209bcc235e"
    sha256 cellar: :any,                 arm64_linux:   "1688a2f82ee7dfeb660acfbdad4852b1cb15504a95cd9793b0e5b37814f7bb40"
    sha256 cellar: :any,                 x86_64_linux:  "f01dbc382bd225b0da22d671a7a6a7f2a5bfbe9acf4e7042d70db05da58d1e33"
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
