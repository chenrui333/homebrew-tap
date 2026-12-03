class InstagramCli < Formula
  desc "Unofficial CLI and terminal client for Instagram"
  homepage "https://github.com/supreme-gg-gg/instagram-cli"
  url "https://github.com/supreme-gg-gg/instagram-cli/archive/refs/tags/ts-v2.2.0.tar.gz"
  sha256 "ef9e0623d9705bdb86a566f7ba944dcd509eb63543de162bab5ffee0d40c5ccc"
  license "MIT"
  head "https://github.com/supreme-gg-gg/instagram-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9359314cd70516e3663ca746fa162cbb66d8583a4bc78f676c1719a2165f8026"
    sha256 cellar: :any_skip_relocation, all: "bc7feae672f310cf633c654bda4f5f6330b19e969c7132123386585bbc2a468b"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "ci", "--no-audit", "--no-fund"
    # The release workflow stamps the tag version at publish time; the tagged source keeps the previous one.
    system "npm", "version", version.to_s, "--no-git-tag-version", "--allow-same-version" unless head?
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch", ignore_scripts: false)
  end

  def install
    system "npm", "run", "build"
    system "npm", "install", "--offline", *std_npm_args(ignore_scripts: false)

    # Remove upstream prebuilt reporter binary so audit doesn't flag non-native artifacts.
    reporter = libexec/"lib/node_modules/@i7m/instagram-cli/node_modules/instagram-private-api"
    reporter /= "node_modules/ts-custom-error/codeclimate-reporter"
    reporter.delete if reporter.exist?

    # Remove node-notifier's vendored prebuilt binaries (x86_64-only terminal-notifier).
    rm_r libexec/"lib/node_modules/@i7m/instagram-cli/node_modules/node-notifier/vendor"

    bin.install_symlink libexec/"bin/instagram-cli"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/instagram-cli --version")
    assert_match "Current Configuration", shell_output("#{bin}/instagram-cli config 2>&1")
  end
end
