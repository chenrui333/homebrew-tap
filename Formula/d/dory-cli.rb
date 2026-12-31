class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.25.0.tgz"
  sha256 "10aa43eab696e86736694a3796f0b3f5afa39eede2fc416614eb89bbdca9c57c"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f13aabf7f200ae7fdf73b9993231071f657c4a9f46e6b6c3bb35ff40a846fcc4"
    sha256 cellar: :any,                 arm64_tahoe:   "833c404048c75be4632c33d745dd67799a0689f9c265465175eb36b868d59e33"
    sha256 cellar: :any,                 arm64_sequoia: "833c404048c75be4632c33d745dd67799a0689f9c265465175eb36b868d59e33"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "818fbf6385d83acacd5a01f71fd2284859ec245e8efd19d8b00d506ceec3a196"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "ce1877840f3122f818e3b0828950990f010ee9b31014f2a5cc1c8948369c691c"
  end

  depends_on "node"

  conflicts_with "dory", because: "both install `dory` binaries"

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
