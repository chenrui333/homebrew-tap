class Mnemo < Formula
  desc "Local-first AI memory layer with knowledge graph and semantic retrieval"
  homepage "https://github.com/zaydmulani09/mnemo"
  url "https://github.com/zaydmulani09/mnemo/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "840dabaf752b5b5ebd385bb353d6eb521581d7ac7963c9bfc43601a89e4b2248"
  license "MIT"
  revision 1
  head "https://github.com/zaydmulani09/mnemo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ac5f74716253257b984ee90e04135836fc6d58e266140dfc998bd78329233b48"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "dcb16f0494ed144f5ef521aaf439b4ff2ecbc64712f2b47c69821a431e1adc2e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bb1a60c77bdc715f453a6dfc231b015fd0bb811d5bc65e41bec1e38a99b6fa50"
    sha256 cellar: :any,                 arm64_linux:   "34848db0a868a6a599631591a5309b62ffdc695aa4a369b0fc0bc76494b962ac"
    sha256 cellar: :any,                 x86_64_linux:  "42703aeaa740d68d8418b39774faa812e41d4d818124711bb71e1735c31f908e"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/mnemo-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mnemo-cli --version")
    output = shell_output("#{bin}/mnemo-cli --not-a-real-option 2>&1", 2)
    assert_match "not-a-real-option", output
  end
end
