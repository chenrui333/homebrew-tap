class Tars < Formula
  desc "Local-first autonomous AI supervisor and sidekick powered by Google Gemini"
  homepage "https://github.com/agustinsacco/tars"
  url "https://registry.npmjs.org/@saccolabs/tars/-/tars-1.70.0.tgz"
  sha256 "63dcaa23c61356e4a3efe33d7cc6ef10d3c384bf763eb3f7e35bb08ed565c878"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "75fd125a86eea01c47ab4ee8ce36a8f3dd9b0fe616c28bee7acb1a10ddb040e7"
    sha256 cellar: :any,                 arm64_tahoe:   "47ca4282868ad867c3c95ba2b6823a0d35dcc3e73cbb4fc99d9f2855fdb4bac1"
    sha256 cellar: :any,                 arm64_sequoia: "47ca4282868ad867c3c95ba2b6823a0d35dcc3e73cbb4fc99d9f2855fdb4bac1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "06fe6778126cf2cf1fdfacf1fb202798c5009cc62b9506e788b84721e87e6660"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "9203b164ff7f439dd3d9706baff5f1e72930e18b377323c39c68d8ca94a1dd08"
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

    # Remove prebuilds to avoid linkage issues
    nm = libexec/"lib/node_modules/@saccolabs/tars/node_modules"
    if OS.linux?
      nm.glob("**/prebuilds").each { |dir| rm_r(dir) }
    else
      native = if Hardware::CPU.arch == :arm64
        "darwin-arm64"
      else
        "darwin-x64"
      end
      nm.glob("**/prebuilds/*").each do |dir|
        rm_r(dir) if dir.basename.to_s != native
      end
    end

    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native_esbuild = "#{os}-#{arch}"
    nm.glob("**/@esbuild/*").each do |package|
      rm_r(package) if package.basename.to_s != native_esbuild
    end

    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native_clipboard = if OS.mac?
      "clipboard-darwin-#{arch}"
    else
      "clipboard-linux-#{arch}-gnu"
    end
    nm.glob("**/@mariozechner/clipboard-*").each do |dir|
      rm_r(dir) if dir.basename.to_s != native_clipboard
    end

    if OS.mac?
      nm.glob("**/@mariozechner/#{native_clipboard}/clipboard.*.node").each do |native_module|
        clipboard_module = libexec/"clipboard.node"
        mv native_module, clipboard_module
        native_module.make_symlink clipboard_module.relative_path_from(native_module.dirname)
      end
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tars --version")

    assert_match "No secrets stored.", shell_output("#{bin}/tars secret list")
  end
end
