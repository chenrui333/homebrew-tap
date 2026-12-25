class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.24.0.tgz"
  sha256 "d86127a671e362e5030d7827f85080569f2d231642b3a1cf67004d9ab6883c98"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "14b5d5f385333eba4cc5df21a8931e904470d12e101c84e533207ff62fdb2416"
    sha256 cellar: :any,                 arm64_tahoe:   "2d0c2faa53f3e900c6ec2536ade63d33339346eea22d481cb2224cb10f190e0b"
    sha256 cellar: :any,                 arm64_sequoia: "c0499f9ff528617c347c17c7c8d8dd8865597d99b128f87bb7f63ada29665b44"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "79b0ffc3d6a8c57b5bb104d01f1f6322c6b6a5c86bd4fe4029320c021f8fc3c8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "d9a4ec57c91db40a2dc6a4697dd21d19a592682df0156a3613ee11803dc3caa3"
  end

  depends_on "node"

  deny_network_access!

  def prepare_package_json
    # Use the source-built JavaScript implementation instead of sass-embedded's prebuilt Dart binary.
    package_json = JSON.parse((buildpath/"package.json").read)
    dependencies = package_json.fetch("dependencies")
    dependencies["sass"] = dependencies.delete("sass-embedded") if dependencies.key?("sass-embedded")
    (buildpath/"package.json").atomic_write(JSON.pretty_generate(package_json))
  end

  def fetch
    prepare_package_json
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    prepare_package_json
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    system bin/"dory", "init"
    assert_path_exists testpath/"dory.json"
    assert_match "Documentation ready in", shell_output("#{bin}/dory build 2>&1")
    assert_match "Start writing your documentation here.", (testpath/"dist/introduction/index.html").read
  end
end
