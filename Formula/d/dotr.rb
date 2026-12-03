class Dotr < Formula
  desc "Dotfiles manager that is as dear as a daughter"
  homepage "https://github.com/uroybd/DotR"
  url "https://github.com/uroybd/DotR/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "239dfab8bfb1f27c21679638d96c9579076e7d0fbe090cd05449c43c5158efbb"
  license "MIT"
  head "https://github.com/uroybd/DotR.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c2c0c385c3a71fcaa1f8f80f92b28f966bec6de6c40e79a27484d18c56277019"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1aad553172def7ed66c5d955ec75ff6e6a047faa9302fad130e730430dd7645a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2b72eb2f8c9ff56f937dd99da0a19ec887b330ba7e3b1abf43747feee5e2f4ce"
    sha256 cellar: :any,                 arm64_linux:   "fdd42e0f079eeed5284c0a0c032f6e528e434942785383b6aa5b6ba4320e8d13"
    sha256 cellar: :any,                 x86_64_linux:  "06c6b8b20d3337ae096f73794e76a3c7283f0d931965f02c4d84fc0a9d2d5081"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"dotr", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dotr --version")

    system bin/"dotr", "init"
    assert_path_exists testpath/"config.toml"
    assert_path_exists testpath/".gitignore"
  end
end
