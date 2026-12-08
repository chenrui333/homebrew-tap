class Httpreplay < Formula
  desc "Replay HTTP requests from a tape file"
  homepage "https://github.com/roy2220/httpreplay"
  url "https://github.com/roy2220/httpreplay/archive/refs/tags/v0.13.1.tar.gz"
  sha256 "04494599a33d3db3b7f843cd72ddb9a6081a55d2561eb485251f7c24f9d3a80c"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "182abcfadbafefc7771d1b8033621a128536842550d754ea2bc6d427a081e09f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "444ff958b5af88694aa7a73e331a4ea11a7109501f770debfa7977800fe1b308"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "444ff958b5af88694aa7a73e331a4ea11a7109501f770debfa7977800fe1b308"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "00e049f6abdcf8ae32ab21decc76580fd9e456714a48d3371bf7c0c79daf83eb"
    sha256 cellar: :any,                 x86_64_linux:  "6ed125c1e334017eb2dacec6ec10d3787c3dae280fe0f31cddf94c2eb13685c7"
  end
  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"httpreplay")
  end

  test do
    (testpath/"requests.txt").write <<~EOS
      https://example.com/api/status
      https://example.com/api/post -X POST -H "Content-Type: application/json" -d '{"key":"value"}'
    EOS

    output = shell_output("#{bin}/httpreplay requests.txt -d -q 1 -c 1 2>&1")
    assert_match "<dry-run> http request: method=\"GET\" url=\"https://example.com/api/status\"", output
    assert_match "final progress: tapePosition=2", output
    assert_path_exists testpath/"requests.txt.httpreplay-pos.dry-run"
  end
end
