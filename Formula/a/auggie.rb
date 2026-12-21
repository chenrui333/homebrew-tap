class Auggie < Formula
  desc "All the power of Augment Code in your terminal"
  homepage "https://www.augmentcode.com/product/CLI"
  url "https://registry.npmjs.org/@augmentcode/auggie/-/auggie-1.3.1.tgz"
  sha256 "f4b257024d41c8b123979d40b3f9fec4ad73424be893a63e6aa107b4c5c0b8f1"
  license :cannot_represent

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "408387166cd2b8af2057e23dc42a7f376a777a68fcf93cd5dc486f2b0a7a32f9"
    sha256 cellar: :any,                 arm64_tahoe:   "15efefdd1c7a3e40217011c98304af462be8b8b0515f2a8afa172d1b8cba4f5b"
    sha256 cellar: :any,                 arm64_sequoia: "15efefdd1c7a3e40217011c98304af462be8b8b0515f2a8afa172d1b8cba4f5b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b6e9ff6bce22925fdd8ff1c6b15c10763ee3de6b31d07f6aac9948c110c9b063"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7ac1d0ec73e4d9ea7655817da836c08c86bb55d4fa559acdb46efa4cd703b9d7"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    system "npm", "install", "--offline", *std_npm_args

    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/@augmentcode/auggie/node_modules"
    (node_modules/"node-pty/prebuilds").each_child { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
    (node_modules/"koffi/build/koffi").each_child { |dir| rm_r(dir) if dir.basename.to_s != "#{os}_#{arch}" }

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["PI_OFFLINE"] = "1"

    assert_match version.to_s, shell_output("#{bin}/auggie --version")

    models = JSON.parse(shell_output("#{bin}/auggie model list --json"))
    assert_empty models.fetch("models")

    output = shell_output("#{bin}/auggie auth status 2>&1", 1)
    assert_match "Not logged in.", output
  end
end
