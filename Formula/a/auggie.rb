class Auggie < Formula
  desc "All the power of Augment Code in your terminal"
  homepage "https://www.augmentcode.com/product/CLI"
  url "https://registry.npmjs.org/@augmentcode/auggie/-/auggie-1.3.0.tgz"
  sha256 "12dc9cc531c292958b8c7eba690a6deb21188bf39898a7fedb20494632c8787a"
  license :cannot_represent

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f4d85195fa69b8dd3587c5852c4beb1c522a74f3efcfd51fd2ed170f574d448b"
    sha256 cellar: :any,                 arm64_tahoe:   "72131fd44ea3c095ea4844291f703435371464c2a8aa12a101e203ab887b9134"
    sha256 cellar: :any,                 arm64_sequoia: "72131fd44ea3c095ea4844291f703435371464c2a8aa12a101e203ab887b9134"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2df0764880dcc7ae32f88ba796fd4912ff37a559b77fc3b05b412192df616d69"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ef4744eedfc4d3e83b54cad02ff96eca378095165a9283bb4e7bf4e66ed1831f"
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
