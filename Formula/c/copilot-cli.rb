class CopilotCli < Formula
  desc "Copilot coding agent directly to your terminal"
  homepage "https://github.com/github/copilot-cli"
  url "https://registry.npmjs.org/@github/copilot/-/copilot-1.0.128.tgz"
  sha256 "1aa2f0deb3af04a40bdd6540c5d1b454aedadf23312f4f7ef08e214d366739a3"
  # license :unfree

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e8e58c85b8c7d137e34d0ebee283bf40e26767e4091cf630b4bc22243d4ebe0c"
    sha256 cellar: :any_skip_relocation, all: "aeafbfd9408d094bf3ccfbf8f34fedf765b278e1c5c00f59de5fe4fcfbf5d46b"
  end

  depends_on :macos # TODO: add linux support
  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec/"bin/copilot"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/copilot --version")

    output = shell_output("#{bin}/copilot -p 'Fix the bug in main.js' --allow-all-tools 2>&1", 1)
    assert_match "Error: No authentication information found", output
  end
end
