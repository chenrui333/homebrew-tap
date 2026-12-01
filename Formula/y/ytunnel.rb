class Ytunnel < Formula
  desc "TUI-first CLI for managing Cloudflare Tunnels with custom domains"
  homepage "https://github.com/yetidevworks/ytunnel"
  url "https://github.com/yetidevworks/ytunnel/archive/refs/tags/v1.1.2.tar.gz"
  sha256 "299cd7d1d47c3a05398efc801bb0e52669b41391b5731190cf2676d3664b6986"
  license "MIT"
  head "https://github.com/yetidevworks/ytunnel.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c4f92e0a3b1f1386859a7fea1a94d6af82f44a5569a13b97a163f2c76f691c44"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ba4f5c9748a8aa172009ee90f8afaf688e1ff966b2288186e59b7ea3fcd0369c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "87a3cfc690c1ba99484e0a2f8ce347f11f3275836261cae83c49461475cb0864"
    sha256 cellar: :any,                 arm64_linux:   "7fbea39a0c9dae6de0395163da553b440e0438608d259cee036456012f73cdaa"
    sha256 cellar: :any,                 x86_64_linux:  "15ccd87c697dcb7747fa9a2ae4ff636c947b3a150139d878befc02e14d691353"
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
    assert_match version.to_s, shell_output("#{bin}/ytunnel --version")

    output = shell_output("#{bin}/ytunnel list 2>&1", 1)
    assert_match "ytunnel is not configured", output

    config_dir = if OS.mac?
      testpath/"Library/Application Support/ytunnel"
    else
      testpath/".config/ytunnel"
    end
    config_dir.mkpath
    (config_dir/"config.toml").write <<~TOML
      selected_account = "work"

      [[accounts]]
      name = "work"
      api_token = "dummy"
      account_id = "abc123"
      default_zone_id = "zone123"
      default_zone_name = "example.com"
      zones = []
    TOML
    assert_match "work", shell_output("#{bin}/ytunnel account list")
  end
end
