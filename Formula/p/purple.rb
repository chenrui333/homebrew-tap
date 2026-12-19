class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.38.0.tar.gz"
  sha256 "1a403dcd5bcadb14a3cf7572c6b416471e53c40f862e8c8bd44c37eb2440a417"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bb1ea682d3bdd851c9829de99f82517d14d3aafa2fa8d7fce42fcf1293189667"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "265c8b3e682751ffe8933be665611fca86e5b86beefd42dbff551b2d34b31a58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d39a6229a9f1c470758651247b0e0a1c3916d31d7580877f459d29573001045e"
    sha256 cellar: :any,                 arm64_linux:   "2f1408d5a53ba7d0895b5a145ce99377bf23b77d227dce331d7689a65cc59631"
    sha256 cellar: :any,                 x86_64_linux:  "d205a4d814a215d8594b7ab390065010119b076ba2977946b0fba3086c7fbd1f"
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
