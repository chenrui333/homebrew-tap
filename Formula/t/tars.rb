class Tars < Formula
  desc "Local-first autonomous AI supervisor and sidekick powered by Google Gemini"
  homepage "https://github.com/agustinsacco/tars"
  url "https://registry.npmjs.org/@saccolabs/tars/-/tars-1.56.0.tgz"
  sha256 "f9c1e42098478e267382ab323bfe3540dabcfbbd059cfe6895658c17c3e63991"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8f500bbf4f425b311cf0e81a252af2c25397a327e48ac29014f3c378fbf793a4"
    sha256 cellar: :any,                 arm64_tahoe:   "f7465cb545aeafcb25d39450efc4a42bfb1b9d7caba6e64fc829a3c56016fc6f"
    sha256 cellar: :any,                 arm64_sequoia: "f7465cb545aeafcb25d39450efc4a42bfb1b9d7caba6e64fc829a3c56016fc6f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "472702015f29c644d0f229f1c2cefe264a2165d33805a7ffaaefd33d8e659305"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "a8741b03802b767fc8b82a048027fcb9928e7eaba3ab1b0ef17f5e222b7c603e"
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
