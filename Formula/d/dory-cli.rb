class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.24.0.tgz"
  sha256 "d86127a671e362e5030d7827f85080569f2d231642b3a1cf67004d9ab6883c98"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "08f02f341f01998198be7018989f0b46a9690b53c5f36e96cbd08db1573b3543"
    sha256 cellar: :any,                 arm64_tahoe:   "928ef7030a3dc2a7c70bedd3469fefdd0fae1b33ad08e3fc73c11b456e74709c"
    sha256 cellar: :any,                 arm64_sequoia: "c553db2c614fc88d475edd21212f45db35a6c78232242bcc8a5b2e211e83ef8a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "af83079a50b1d9131089cd89c05895e880491a56f79af8f93e44c4622ff9949d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "424ea07d7d00ec47820423597951a0c6967830f296910badadaa5947ae143c16"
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
