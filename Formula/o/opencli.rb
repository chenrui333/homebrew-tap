class Opencli < Formula
  desc "Make any website your CLI, AI-powered"
  homepage "https://github.com/jackwener/opencli"
  url "https://registry.npmjs.org/@jackwener/opencli/-/opencli-2.2.0.tgz"
  sha256 "0f0ec2275e7c24e3207ac06d6dc156dc90eebdbe80637e0fdbb6f4a7a51b66f1"
  license "Apache-2.0"
  head "https://github.com/jackwener/opencli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fe6c118e16ee40df5db0bd2a918deead7e7f9f2c174766e8ff99b547e4db56f2"
    sha256 cellar: :any_skip_relocation, all: "4d5c4d7a984a78efc306ceebd6c0e36fcc0b99b1ae8a4c95d8fe7717414d3755"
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
