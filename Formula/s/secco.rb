class Secco < Formula
  desc "Local package testing made easy"
  homepage "https://secco.lekoarts.de/"
  url "https://registry.npmjs.org/secco/-/secco-4.2.0.tgz"
  sha256 "56046d3c1c8d780be04137e080fd37c311027092965677c7e9bf38cd8080cf9d"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "17dffccc5ae1cf87ca5e96f5c78d84000147f735699d52fdc5d5eb1ba9f77519"
    sha256 cellar: :any, arm64_tahoe:   "fdda404eb5b5573f44ee3963364dcce505ca7f66ba442eb4329dc540c73298c6"
    sha256 cellar: :any, arm64_sequoia: "1d59a7238bd90eac11f6a880c0e5f089432cd8e86dbf81f2b73d912ae3efc04c"
    sha256 cellar: :any, arm64_linux:   "bf1eb106dd6e1a05b6eabe32cac691c4a3bfea692a7ebd6a9e7bba9009768de7"
    sha256 cellar: :any, x86_64_linux:  "d72308c6edfbf8cd559eea64cea96f211b255bd615dd22435ee40ab4c7b179ca"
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
