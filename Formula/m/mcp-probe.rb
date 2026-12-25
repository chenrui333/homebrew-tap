class McpProbe < Formula
  desc "Debugger and TUI client for MCP servers"
  homepage "https://github.com/conikeec/mcp-probe"
  # The published CLI crate includes Cargo.lock, unlike the GitHub archive.
  url "https://static.crates.io/crates/mcp-cli/mcp-cli-0.3.0.crate"
  sha256 "a53ba3afe902532f3ec580f1b8c3be8acb3fc402afc218917024738ce8470c46"
  license "MIT"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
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
