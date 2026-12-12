class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.21.0.tgz"
  sha256 "f63c42c94c58ee8a9d3ed8f347fa36577eb11d96156a82a501164644e2ce574b"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f1e9d64445b842b986afdbac606478b8c31b6d99dd395a0849f17a972f3c774f"
    sha256 cellar: :any,                 arm64_tahoe:   "7e27f3232d4864583ed1db91e563ee4ec5946310e9d618b15d2eed1b27aa2d55"
    sha256 cellar: :any,                 arm64_sequoia: "7e27f3232d4864583ed1db91e563ee4ec5946310e9d618b15d2eed1b27aa2d55"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "353c62589bd31619933459f9f794c6e06e55c474482eb5dbbadfbee5b21d9a2a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "a171997f601c7fcc48446d83449909685d227a31adecb8a1334c8f169fc80923"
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
