class RedisPane < Formula
  desc "TUI for browsing and editing Redis and Valkey databases"
  homepage "https://redis-pane.github.io/redis-pane/"
  url "https://github.com/redis-pane/redis-pane/archive/refs/tags/v1.1.2.tar.gz"
  sha256 "c94c97357440922e3400ba87cdac27e7522bb57d8952aadbfe0386d447da6690"
  license "MIT"
  head "https://github.com/redis-pane/redis-pane.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bcbe4d85e6d353a01ca89a82bee04c654a949973333edb711d60588fc732fedb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a687d7d8c57f0cab7d48ef73110ad59f2f8053f7df42fa6a586b0c738469c332"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "acdc9bd965bac26b318caf3d83cdf30d191d04144b58f18250d1989d2208b608"
    sha256 cellar: :any,                 arm64_linux:   "0cea4555818222b31889126e0e874eb02e46c68f55138a015bbc7357c0f33322"
    sha256 cellar: :any,                 x86_64_linux:  "d00cea4fc287c63978c9d9e26b1a27e8717099cb4882e8aff2e42f853d81c6bd"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/app")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/redis-pane --version")

    config = testpath/".config/redis-pane/config.json"
    config.write <<~JSON
      {
        "defaultProfile": "staging",
        "profiles": {
          "staging": { "host": "cache.example.com", "port": 6380, "db": 2, "env": "staging" }
        }
      }
    JSON
    config.chmod 0600

    output = shell_output("#{bin}/redis-pane --print-target")
    assert_match "cache.example.com:6380/2", output
    assert_match "from profile staging", output
    output = shell_output("#{bin}/redis-pane --profile prod --print-target 2>&1", 3)
    assert_match 'no Profile named "prod"; available Profiles: staging', output
  end
end
