class Tars < Formula
  desc "Local-first autonomous AI supervisor and sidekick powered by Google Gemini"
  homepage "https://github.com/agustinsacco/tars"
  url "https://registry.npmjs.org/@saccolabs/tars/-/tars-1.56.0.tgz"
  sha256 "f9c1e42098478e267382ab323bfe3540dabcfbbd059cfe6895658c17c3e63991"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9dee4b279124ddbe932bde44a457680fe3aadddb4e47bdb783c004e84c763099"
    sha256 cellar: :any,                 arm64_tahoe:   "f94d98753a2f2fe6ec15de4f76ff1288f82a910f054f49bd2865c4203f4163d0"
    sha256 cellar: :any,                 arm64_sequoia: "f94d98753a2f2fe6ec15de4f76ff1288f82a910f054f49bd2865c4203f4163d0"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "88ca2369f81f611a1db0b104c02fe2a107d6d914b58c35f1edc5321195352807"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b3d7751b540eef558f3036477d9db80bed07b9c21396c6be469edb322fdbeacf"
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
