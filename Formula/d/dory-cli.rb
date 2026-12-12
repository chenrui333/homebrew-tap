class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.21.0.tgz"
  sha256 "f63c42c94c58ee8a9d3ed8f347fa36577eb11d96156a82a501164644e2ce574b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "302a1ff557ee1cf39ef0af6ac34a4c8642488d92489c06c60b231a6283047d34"
    sha256 cellar: :any,                 arm64_tahoe:   "8c3951799e5ef924c04621f18aefef3bf8af8a427792b749ac154a3339a4ff6c"
    sha256 cellar: :any,                 arm64_sequoia: "8c3951799e5ef924c04621f18aefef3bf8af8a427792b749ac154a3339a4ff6c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d962e949e107149aa37e18f6812d0785dffe20a42a20215c06577f978e8493d0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1563aef6afbd9d338d7a116bf5b4e1f4054de246e570a1eaa191e28f360c8ee1"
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
