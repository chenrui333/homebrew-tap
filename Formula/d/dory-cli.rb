class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.22.0.tgz"
  sha256 "da2ab1fbb392e172c64118a1e665d8bfd01a18083eab5530838bcfad895a7ff3"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5be3fda8e887e7990490d08bebc010585374ca7ead6ba3d60c75975aa0fdac55"
    sha256 cellar: :any,                 arm64_tahoe:   "3b3deff876af33d2d2e7c845f0c502c0f27cd4e34f0a71fd4ccb09893337bcbd"
    sha256 cellar: :any,                 arm64_sequoia: "3b3deff876af33d2d2e7c845f0c502c0f27cd4e34f0a71fd4ccb09893337bcbd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "bff61a359b2bbb424b563de5befad368a4d199c019808cb076f3799d93f974d2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ecc54eb1fcb3a912b90559829ee5ccd7a18285c26bb682c543421eaebdf85882"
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
