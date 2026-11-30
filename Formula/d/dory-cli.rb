class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.17.0.tgz"
  sha256 "b2fc836c29eebbb85ae8df202cec131f9acb288b3424d5da8f39dea34b7c4f2b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8caafe6a489258239c9c6a3cf7ecb09ada70e6f51f5dae14c426904b32c7dc90"
    sha256 cellar: :any,                 arm64_tahoe:   "f6daaeaef5f69504567482a1ef1030622018662b5b7aa353765fa8fd4d347666"
    sha256 cellar: :any,                 arm64_sequoia: "f6daaeaef5f69504567482a1ef1030622018662b5b7aa353765fa8fd4d347666"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "eabb2fa45fd856e85416f75d824b796b4fa160746f4ca4717c3be3835fbddd75"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "888d7c5abd4158526ef4a12253c0c63e3c0c9ae71754850c29746ee6a616ea23"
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
