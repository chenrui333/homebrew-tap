class Knip < Formula
  desc "Declutter your JavaScript & TypeScript projects"
  homepage "https://knip.dev/"
  url "https://registry.npmjs.org/knip/-/knip-6.57.0.tgz"
  sha256 "05806ec67bf72f7b1a5b032ea4ff81c06765e525177d7b2c6cb9e0cd920a09d0"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e954d8e1ab2c7d26f2146da0fc70f5567e775e5349fce4a6cedec478661b02be"
    sha256 cellar: :any,                 arm64_tahoe:   "81d93e727603db243e323602b5fff96cf41d3ee7d34ea3a928f8ed1adbc3b89b"
    sha256 cellar: :any,                 arm64_sequoia: "81d93e727603db243e323602b5fff96cf41d3ee7d34ea3a928f8ed1adbc3b89b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9610e0f9505bf67a1c4a340395ab10fd31ec767a9a3a37cadff5850532aa1e3c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "c8b64b4585da23e6dda68f9bdf3073c53de9fe12905868dd0329d041b7414976"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"package.json").write <<~JSON
      {
        "name": "my-project",
        "scripts": {
          "knip": "knip"
        }
      }
    JSON

    assert_match version.to_s, shell_output("#{bin}/knip --version")

    system bin/"knip", "--production"
  end
end
