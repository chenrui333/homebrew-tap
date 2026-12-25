class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.40.0.tar.gz"
  sha256 "14d205ea20d1547eae0cd3c2a459a03b8bd8e15a157611ec3359881d7cc11aa4"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ce2df208d571d21fce1c368260b65fcfa9a278822b12731aa01bcda67922d362"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "69d43e3a0d0163f8da065c935ec18dddf7317d33ecf67274bab9db5e63d9da57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8295870f8213779a40f4efc0e0e1d3cf0998d80a154845b4ccb70064047a808f"
    sha256 cellar: :any,                 arm64_linux:   "ba1dcee2b38dc137ca2064f9a563a0a219e0549f2d1f70ba8502df5c51f4caee"
    sha256 cellar: :any,                 x86_64_linux:  "6d4dd95330cb8127a2a703be1e2287cb14eff544414f883ff37dc406ef0cae9a"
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
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4") if OS.linux?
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
