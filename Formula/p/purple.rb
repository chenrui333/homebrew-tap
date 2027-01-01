class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v4.8.0.tar.gz"
  sha256 "5e26aed5c64da79f3174ddd13a87b951e347478980cb143b908532176e8c9748"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9b68fa0949b18fd183206b0d48c8b45c837e2936148493f48b20d2396e1e949f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "360a012a4edd88f21027472355a5e53b699aea3d95d79f0e399b741bc5b80e28"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4575d2a00470316b44a534917c53ce7f89f2b8ad2bba4b0b4b1a8e5d040f7fa7"
    sha256 cellar: :any,                 arm64_linux:   "c3ed271fc0d0fcb456331b49421fb9fd7c5db31c615aa08ec92c02b0c89ef0f5"
    sha256 cellar: :any,                 x86_64_linux:  "c7a3f37dc909fd05eee31f8582cefdadb9fdbe65c8d9dc77f9b100b9b0f370f6"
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
    assert_match version.to_s, shell_output("#{bin}/purple --version 2>&1")

    (testpath/"ssh_config").write <<~EOS
      Host tap-test
        HostName 127.0.0.1
        User nobody
    EOS

    output = shell_output("#{bin}/purple --list --config #{testpath}/ssh_config")
    assert_match "tap-test", output
  end
end
