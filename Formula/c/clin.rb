class Clin < Formula
  desc "Terminal note management application"
  homepage "https://github.com/reekta92/clin-rs"
  url "https://github.com/reekta92/clin-rs/archive/refs/tags/v1.0.3.tar.gz"
  sha256 "7196996171b7f14c900eb752529237a88731b97b39fa1a37a4269728f04617cd"
  license "GPL-3.0-only"
  head "https://github.com/reekta92/clin-rs.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "32b17e17cfa887752c13b4c961d06b7cf1d53e8573d8b63184c5ecb1bc8c640d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c2d4e335f0a214063f153a9b28a3d6bb4c20336c257c3e0f6dfb8461d3645891"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "43a4ebd18d2facbd612bb0902c75e9b97324a6e0f55af6da9a592ee7e3d7ec96"
    sha256 cellar: :any,                 arm64_linux:   "2798178a8c9bb1cceba87861a57888706a9d616f5d0cae252c18703e8f4782eb"
    sha256 cellar: :any,                 x86_64_linux:  "145e2107d33adcfdd247902fb953ebe2a4cb96f1fb004709914217c5b7fefb4a"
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
    assert_match version.to_s, shell_output("#{bin}/clin --version")
    output = shell_output("#{bin}/clin --config #{testpath}/config.toml config path")
    assert_match (testpath/"config.toml").to_s, output
  end
end
