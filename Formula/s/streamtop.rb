class Streamtop < Formula
  desc "Terminal monitor for HLS, DASH and IPTV streams"
  homepage "https://github.com/Jorji49/streamtop"
  url "https://github.com/Jorji49/streamtop/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "f8e13d7639d315f670d2b33ef2614cd12ca57bb3b1a9db399b8ca4d30de0f6ce"
  license "MIT"
  head "https://github.com/Jorji49/streamtop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ea94be3494cbaae885c2131a897fbb018f5949edece3c7c458eb7e30d60b5c51"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "05ce5e5b58ce87d19059772315bc91cd05a5f794c3f90ecd617bbb210f0d8f5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "894f79c909c10d1f168921fac444fbdd4dfdb046fa65e5f3c241c89c1de351c8"
    sha256 cellar: :any,                 arm64_linux:   "685a2f7d3f2d9b7e409d52e218e8d7bc8fc73e09c6dac117a563aa79d73a005b"
    sha256 cellar: :any,                 x86_64_linux:  "a40db497b43e92da76c02c5831c67098282c3e0f4d6f57c909d46557f7b09e40"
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
