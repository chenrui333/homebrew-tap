class Twig < Formula
  desc "Terminal-based JSON and YAML viewer for exploring large files"
  homepage "https://github.com/workdone0/twig"
  url "https://github.com/workdone0/twig/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "447f1f6edc2a3075b5647fc947682f4335670449c32b0ec1b59709fb250342f5"
  license "MIT"
  head "https://github.com/workdone0/twig.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2d4d5d1456a744724a6d6757e0e7e27b19154cc63ea194c4ed21c1aced63d29e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fa133553b2fd43a3b3d23889d56d1418e705719e54dc1834e4ab88b59b9451e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a164d4e5c31c44f793c899c940bc1f912b01c8327feea9f2fb9c41a0eb663702"
    sha256 cellar: :any,                 arm64_linux:   "0a3db1a4da51c01187b7528f8443eff4e91470d73932a2a4d832ca00694dbc66"
    sha256 cellar: :any,                 x86_64_linux:  "121d2ee8314e241f934d3c6cf5aee5476f5c8d44017be42c2bb8bef9227a710a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"sample.json").write <<~JSON
      {"a":1}
    JSON

    assert_match version.to_s, shell_output("#{bin}/twig --version")
    output = shell_output("#{bin}/twig --print #{testpath}/sample.json")
    assert_match '"a": 1', output
  end
end
