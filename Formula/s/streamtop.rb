class Streamtop < Formula
  desc "Terminal monitor for HLS, DASH and IPTV streams"
  homepage "https://github.com/Jorji49/streamtop"
  url "https://github.com/Jorji49/streamtop/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "f8e13d7639d315f670d2b33ef2614cd12ca57bb3b1a9db399b8ca4d30de0f6ce"
  license "MIT"
  head "https://github.com/Jorji49/streamtop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "be0adcdb358e2d559ee38c865f2a69402336be155270290eb8f37fbf5e723345"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "32cefc2dab0d6f90501b45804f15982fb1c8fc2d751f49a5bde85109b140ad77"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a78a3d51322156b44d4aaebe90df6eb10dcd6482325a73ac25ed7c1e1ec31a5d"
    sha256 cellar: :any,                 arm64_linux:   "59570727494e36820e4ce7a8ae11b1f1c3a56c3a0068d8e028b391a9be6999d8"
    sha256 cellar: :any,                 x86_64_linux:  "611a51dde369a419f3846dd756f32109173456c6629d26d23fb8d06d2264cd37"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  service do
    run [opt_bin/"streamtop", "--agent", etc/"streamtop.toml"]
    log_path var/"log/streamtop.log"
    error_log_path var/"log/streamtop.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/streamtop --version")
    (testpath/"empty.toml").write("streams = []\n")
    output = shell_output("#{bin}/streamtop --agent #{testpath}/empty.toml 2>&1", 1)
    assert_match "agent config has no [[streams]] entries", output
  end
end
