class DoryCli < Formula
  desc "Lightweight static site generator for technical documentation"
  homepage "https://github.com/clidey/dory"
  url "https://registry.npmjs.org/@clidey/dory/-/dory-1.19.0.tgz"
  sha256 "f3523e89703f84d72f21dba69ef7b92a5fbad92041d4217ecf7ebe52c7d9c6b6"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4af66a7a8451680a52842650f356153ea6349313453b0744e8b76c9e523d519f"
    sha256 cellar: :any,                 arm64_tahoe:   "b7483fe49681765ed946035e7d3240d85d8a1458e8a10d56f6354a6c0ad55c7a"
    sha256 cellar: :any,                 arm64_sequoia: "b7483fe49681765ed946035e7d3240d85d8a1458e8a10d56f6354a6c0ad55c7a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "704fa6562fe933925644936b87c591b944ea0ef67c958fcbe0d004ae528b978c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1550bc9cb942b69767287ab6b9aebd5c711ce3ff880ba17c9396aa129a90c6e3"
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
