class Wolfpack < Formula
  desc "Mobile and desktop command center for controlling AI coding agents"
  homepage "https://github.com/almogdepaz/wolfpack"
  url "https://registry.npmjs.org/wolfpack-bridge/-/wolfpack-bridge-1.7.0.tgz"
  sha256 "bf927ead393d46824efe1dccb1866d62535f1660479747d557a46f981ecd4426"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ef8a1fbda3ee151ef6155f47a5314434eedffe02acd9e7d2255466b73e8f196c"
    sha256                               arm64_tahoe:   "909ff8bc8ca0fc8435f7bf7e2c9ab76e2035f3b9047e61d5ac45a8f50d42df2e"
    sha256                               arm64_sequoia: "909ff8bc8ca0fc8435f7bf7e2c9ab76e2035f3b9047e61d5ac45a8f50d42df2e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "289f79fbd61016cbdecd97d0baf0680b0fd4063867763cc50005f5498c10fdd1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "da80f95d3b7839de129b15b86142f4926077265753609b58dcc38a77a4bae0e5"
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
