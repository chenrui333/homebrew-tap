class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.22.2.tgz"
  sha256 "7e39347d9ed06823ac8d1c693a7fa05aafeaf5e5949715a90dcb2bfedf8a6b3b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1bb9d286a0fa40708689833b0f85764ea9a374aa4762b2bec2281ad912820606"
    sha256 cellar: :any,                 arm64_tahoe:   "75a9d673a85d9311399bcc402d6df8f2dbe52e28abc4b8765f0cbabb9f76d83a"
    sha256 cellar: :any,                 arm64_sequoia: "75a9d673a85d9311399bcc402d6df8f2dbe52e28abc4b8765f0cbabb9f76d83a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a599a1aaeb4eda2498e4d021eb3f6cd2676b9b92c5ece8c2ec5e0c36d22b6ce1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5f3216693cc12312c99c3b13487131f04c56c4c49b948feb32043ea645c3c190"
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
