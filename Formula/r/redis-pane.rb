class RedisPane < Formula
  desc "TUI for browsing and editing Redis and Valkey databases"
  homepage "https://redis-pane.github.io/redis-pane/"
  url "https://github.com/redis-pane/redis-pane/archive/refs/tags/v1.1.2.tar.gz"
  sha256 "c94c97357440922e3400ba87cdac27e7522bb57d8952aadbfe0386d447da6690"
  license "MIT"
  head "https://github.com/redis-pane/redis-pane.git", branch: "main"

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
