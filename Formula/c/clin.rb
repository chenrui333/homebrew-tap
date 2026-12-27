class Clin < Formula
  desc "Terminal note management application"
  homepage "https://github.com/reekta92/clin-rs"
  url "https://github.com/reekta92/clin-rs/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "1fc5a5ebbfa704ab2df535fec492410c4216878c0934cabc0c416ee73642e552"
  license "GPL-3.0-only"
  head "https://github.com/reekta92/clin-rs.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "76c62471a4d5e88dc9bc75cb5109ee36554dc935927ce7bac764d7122ccdde5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "26f43c41bccfecbae3a09e44a2314bab533b0f35afe26eea6c8466510aa46c04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8432b960a1d4952726975ab3484418039738fb6c91ee9d058c98262e718082c1"
    sha256 cellar: :any,                 arm64_linux:   "8ced4f3972eb1dc338fa68284b502e3c37b48734c14dd2d9c667ed3ae9e65d97"
    sha256 cellar: :any,                 x86_64_linux:  "0214a221ee253b048e857b5dc97d0c09891fdbfbd1eb237f3f15cdc1979733f6"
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
