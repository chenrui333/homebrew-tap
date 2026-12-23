class NestCli < Formula
  desc "CLI tool for Nest applications"
  homepage "https://nestjs.com/"
  url "https://registry.npmjs.org/@nestjs/cli/-/cli-12.1.0.tgz"
  sha256 "299a6f8177872f5f64ecf1d3193a138c0e31ee9f8d07423224913bc77cc11ab5"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5cb633c94b0fb63b20c080c703517fde8fca30569e12fe70a086f53e290a13bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "df49392bf35f288f9c825e13691cd1cb7900a2c65ed31b434708b98dcf16abc6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d94fc68e03bfc4bd10c99dc1ccaaa3df8364db73d02b99a13d0399f1a4e1eb54"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "fb0b71be0f347fc4529a18f20f266e9f77b5d2572a162ced99e3817002db50e0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "fb0b71be0f347fc4529a18f20f266e9f77b5d2572a162ced99e3817002db50e0"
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

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    libexec.glob("lib/node_modules/@nestjs/cli/nest-app/node_modules/{@napi-rs,@swc}/*")
           .each { |dir| rm_r(dir) unless dir.basename.to_s.include?("#{os}-#{arch}") }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nest --version")

    output = shell_output("#{bin}/nest info")
    assert_match "System Information", output
  end
end
