class Secco < Formula
  desc "Local package testing made easy"
  homepage "https://secco.lekoarts.de/"
  url "https://registry.npmjs.org/secco/-/secco-4.0.2.tgz"
  sha256 "a49dc105f462e36990623b2ef1144522b87597808c3c02de3a374e1cf6ca8b37"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "35ed731601810554083616cf1bf4ce6f984163a1603707434db2493c7f86822d"
    sha256 cellar: :any, arm64_tahoe:   "1485386b66aaa9531aee9888f18fc69c5da19a71f89f42c952ff32f89dd7ddbe"
    sha256 cellar: :any, arm64_sequoia: "1485386b66aaa9531aee9888f18fc69c5da19a71f89f42c952ff32f89dd7ddbe"
    sha256 cellar: :any, arm64_linux:   "93c18b611aff780c6e04d4b5f85bc6063394db5765b86f280043b9ae9139d920"
    sha256 cellar: :any, x86_64_linux:  "89b869a61cf208c2786d4624ce6dd6f37a27a2a7c9b9a3c3b15da4dd24badf76"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec/"bin/secco"

    node_modules = libexec/"lib/node_modules/secco/node_modules"

    # Remove incompatible pre-built Bare module binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-buffer,bare-fs,bare-os,bare-path,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/secco --version")

    (testpath/"package.json").write <<~JSON
      {
        "name": "test-package",
        "version": "1.0.0",
        "packageManager": "npm@10.0.0"
      }
    JSON

    system bin/"secco", "init", "--source", testpath, "--yes"
    assert_path_exists testpath/".seccorc"

    output = shell_output("#{bin}/secco --scan-once 2>&1", 1)
    assert_match "You haven't got any source dependencies in your current `package.json`", output
  end
end
