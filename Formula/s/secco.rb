class Secco < Formula
  desc "Local package testing made easy"
  homepage "https://secco.lekoarts.de/"
  url "https://registry.npmjs.org/secco/-/secco-4.1.0.tgz"
  sha256 "a878a8ad8c42cae71340fcf488079094ec8b5de3b60b897bfe45072d1654f3e7"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0541708530707e214ec49153eec445ce855743e19377429af0ebc55fb9e08f29"
    sha256 cellar: :any, arm64_tahoe:   "2a684b44c6058cf9aac2d824e45f3114e0df53a98130491b473ae8e244115b6b"
    sha256 cellar: :any, arm64_sequoia: "2a684b44c6058cf9aac2d824e45f3114e0df53a98130491b473ae8e244115b6b"
    sha256 cellar: :any, arm64_linux:   "6f4f2c5e781e11ab58032f899e1ef5bc422972135ad245553356de1fe939630c"
    sha256 cellar: :any, x86_64_linux:  "bcaa0e992d40bcc43a371735524c54999df78c02db8b39d4fca22e39e82026c8"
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
