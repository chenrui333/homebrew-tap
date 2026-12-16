class Tars < Formula
  desc "Local-first autonomous AI supervisor and sidekick powered by Google Gemini"
  homepage "https://github.com/agustinsacco/tars"
  url "https://registry.npmjs.org/@saccolabs/tars/-/tars-1.53.1.tgz"
  sha256 "38a4a8a318a7f0cb9768c3d453d79b7aec4105660f1c18e3cf11ce681bff69c5"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0762a6aedcdea40a274e4e4ca242e81355a7e8cb8ce45055f715e8945981a005"
    sha256 cellar: :any,                 arm64_tahoe:   "129915d2a298a8d6ba8732f92340487fa4bf872dcc180daa8805247659d0fa01"
    sha256 cellar: :any,                 arm64_sequoia: "129915d2a298a8d6ba8732f92340487fa4bf872dcc180daa8805247659d0fa01"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "321c55e33599c7df7acb680955921e63ed21f820d1a73e58260a65809b20a17b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6678b791687de6d0159bd61f7f5210efc2e4eb7b970cb45a4e443e5cdf369810"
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
