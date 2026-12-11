class Opencli < Formula
  desc "Make any website your CLI, AI-powered"
  homepage "https://github.com/jackwener/opencli"
  url "https://registry.npmjs.org/@jackwener/opencli/-/opencli-2.1.0.tgz"
  sha256 "41091e7403b180a1ab5acb5590a0386c719e5565b76e98a38c3913074597ceb6"
  license "Apache-2.0"
  head "https://github.com/jackwener/opencli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6874c2f98d811873685d8af2764db3c23ddf21aa30c74dea9029682f6b13d9fe"
    sha256 cellar: :any_skip_relocation, all: "6ac85461c0d8dc30cdb40c935ecc572039e66f4db142d94f570ac26f2261944a"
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
    assert_match version.to_s, shell_output("#{bin}/opencli --version")
    output = shell_output("#{bin}/opencli --not-a-real-option 2>&1", 2)
    assert_equal "commander.unknownOption", JSON.parse(output).dig("error", "code")
  end
end
