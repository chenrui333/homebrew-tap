class Secco < Formula
  desc "Local package testing made easy"
  homepage "https://secco.lekoarts.de/"
  url "https://registry.npmjs.org/secco/-/secco-4.2.0.tgz"
  sha256 "56046d3c1c8d780be04137e080fd37c311027092965677c7e9bf38cd8080cf9d"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dd2be0830508462d5547854ee798600fc2c9e33b3adbaaaf27f4f6fb2b8fd4ba"
    sha256 cellar: :any, arm64_tahoe:   "fe00914316d4187c7e1bd349c4b11c189d0f9481b1058ab2a9b15ab60e3649ba"
    sha256 cellar: :any, arm64_sequoia: "fe00914316d4187c7e1bd349c4b11c189d0f9481b1058ab2a9b15ab60e3649ba"
    sha256 cellar: :any, arm64_linux:   "9e370e4facc4926cb37107fdb88f25cace9d95abecb6d0715401cce390917ebb"
    sha256 cellar: :any, x86_64_linux:  "c7e95fdf0b6325c3cbaefd2b24bea54830a278a979cdfb534dfb4141a4881ac2"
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
