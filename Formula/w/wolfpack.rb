class Wolfpack < Formula
  desc "Mobile and desktop command center for controlling AI coding agents"
  homepage "https://github.com/almogdepaz/wolfpack"
  url "https://registry.npmjs.org/wolfpack-bridge/-/wolfpack-bridge-1.6.29.tgz"
  sha256 "ab15689c0a180033348a896695d91cd0bbcb3220cf83647647d794674ef8387b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cfb204bd76e60ebd3815571ed0d3c7d81d31470b249a4a2f5eccc4997e99a6c0"
    sha256                               arm64_tahoe:   "4ee8f8ea0c3917eff78fdd4ecf895ae045461475afe8b73be86fd04c1f2019ea"
    sha256                               arm64_sequoia: "4ee8f8ea0c3917eff78fdd4ecf895ae045461475afe8b73be86fd04c1f2019ea"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "34c9086df551ea040e24217755fc381b8c365d9e70b083fa73173f2a5564b7fa"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "c5314083b2449fb40174580b757848e5435dc35960c43808823effb32bc2d71d"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wolfpack --version")

    output = shell_output("#{bin}/wolfpack not-a-real-command 2>&1", 1)
    assert_match "Unknown command: not-a-real-command", output
  end
end
