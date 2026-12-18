class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.36.0.tar.gz"
  sha256 "71820b73c838bf7287085c89ac3aa530438be7874b3edbf6a7cade8ab21d3120"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "647cac42157a9fe6bc616138ff3acbf7f0add20efc69ad3769bbd6f23da9ceb8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "50d9e8c174607ac28515f785d1afc66ec8a5f6ddbd421f77017ccfc46de5dfc9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2c49254e6ad59bfad340c5e1674c160cd9497a1d0c006391f0429a98acf50fa0"
    sha256 cellar: :any,                 arm64_linux:   "e63670afe8c3d4e843b021aaa16cd85bd562730584f6d4aa2e18b498cf835360"
    sha256 cellar: :any,                 x86_64_linux:  "9b9b9c0fbe080349cadf766a0d80193fa87577727b8320803689d95004738fb7"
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
