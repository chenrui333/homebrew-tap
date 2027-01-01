class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v4.7.0.tar.gz"
  sha256 "a94a14376b122c10ed9ac047773d1b55d3f833875e112ba87113874eb95d4506"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "319083612b5bc5cdb031225fe5465bedfdb7f5b1c28b1c1cbe3da0584ae3d3f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4cc0f9fc73b846fdd6f92f896da258bbb73e95e0d507771d4f39d9b123cacb40"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "00d8487ba929d747edad76a509ed904ca94af53cd39ff61b5c3a0ef7786767be"
    sha256 cellar: :any,                 arm64_linux:   "ad006ad7036f0e79652e274d654851f2910d83c94264609f581d89e1f69e11e3"
    sha256 cellar: :any,                 x86_64_linux:  "169f6c838e74219f30ad444bfaf4e9e0749ab4acb9644af9149133192c86a0c5"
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
