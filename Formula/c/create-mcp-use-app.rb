class CreateMcpUseApp < Formula
  desc "Project scaffolding tool for mcp-use applications"
  homepage "https://github.com/mcp-use/mcp-use"
  url "https://registry.npmjs.org/create-mcp-use-app/-/create-mcp-use-app-2.2.0.tgz"
  sha256 "ae10c11688fb3dbeca66f026154739c67aa6e7cc16e54e9f6b8f5e21e26cf44d"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "abdd6c314ad8322c09477d6e7f2ff2e1e8239348db21834f9097461ffe0cb00b"
    sha256 cellar: :any_skip_relocation, all: "ec99c5f83fa638838a27a5daa2308ce38017f6c9a7e35bbbac01de97086acb0d"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/create-mcp-use-app --version")

    # create a test app
    system bin/"create-mcp-use-app", "test-app", "--template", "starter", "--no-install", "--no-skills",
           "--sdk-version", "1.34.0"
    assert_path_exists testpath/"test-app/package.json"
  end
end
