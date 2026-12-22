class Tars < Formula
  desc "Local-first autonomous AI supervisor and sidekick powered by Google Gemini"
  homepage "https://github.com/agustinsacco/tars"
  url "https://registry.npmjs.org/@saccolabs/tars/-/tars-1.62.0.tgz"
  sha256 "904fbb3787ce60f9524fffa491fdd16a32ce5da505d851ce587dce6e990c7a31"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f20f63a8bed9b56f08af600710a3bdce8b4ed758cb40ccfca734dd56fa97ea7f"
    sha256 cellar: :any,                 arm64_tahoe:   "e9353bc9370b78fdad57c90abcc1ee444e03d238c99e1ec3e8642813d27c7398"
    sha256 cellar: :any,                 arm64_sequoia: "e9353bc9370b78fdad57c90abcc1ee444e03d238c99e1ec3e8642813d27c7398"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "049e1296c3c818dc076346466ee7bc215d45d1e9402e659c9e798d8e828a478e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "25f40ce6fcea0fbd2d7f27d97dec0f8780974be7c2679e4cdf78e39b8ae1160a"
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
