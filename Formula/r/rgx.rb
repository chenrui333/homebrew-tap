class Rgx < Formula
  desc "Terminal regex tester with real-time matching and multi-engine support"
  homepage "https://github.com/brevity1swos/rgx"
  url "https://github.com/brevity1swos/rgx/archive/refs/tags/v0.14.5.tar.gz"
  sha256 "48cec9ca905af3338346aaa2d87a42661a6126004bbd785811cd6747302485e9"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/brevity1swos/rgx.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d5319a7e0cc90d2c55ec7415b9999278a9c7444f3f907f5aecdf69305030ee31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "404511dccd043979cda540e6a647ac2f81f5543a5c7013418a9378b7422fa279"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1a6b9a98edcff185062001864d3d5ff14b1fd953c1ddc67f42c48b31942d728c"
    sha256 cellar: :any,                 arm64_linux:   "c3b1720897c8a6044ff3f377cc784236892322fd4b70087292ffba3576466c8b"
    sha256 cellar: :any,                 x86_64_linux:  "fe47e437a7271ce3bbc7629bbea0974ecda76956859eee09f4ee5dca64dde2eb"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"rgx", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rgx --version")

    assert_equal "42\n99\n", shell_output("#{bin}/rgx -p -t 'hello 42 world 99' '\\d+'")
    assert_equal "3\n", shell_output("#{bin}/rgx -p -c -t 'a1 b2 c3' '\\d+'")
  end
end
