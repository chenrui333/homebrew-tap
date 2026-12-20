class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.39.0.tar.gz"
  sha256 "823a6a0606d341d5293006f1480ac889810bb8108ac90e75187f8a0079892915"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "83e7d08ae17c6d6328c2d010619fcc403c82d3432266ffe83f4da1d1736c22b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "44c54733bd02ad2668b8da56141d8589c936e1b88dd120c394e48295f6ccfe21"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2bd4989e34c095641f43b6f652d4f50af0455a4c68ed88c19dc77bbf11828ec6"
    sha256 cellar: :any,                 arm64_linux:   "a9ae356b544dd48436855461c23d6e04a127bbd6f416047a8c7bb2dcb1b7a2f4"
    sha256 cellar: :any,                 x86_64_linux:  "c6ddd90f81945b8be1b13ba8ad276e5c1360d5ef3597419bf07273ca3d63fba6"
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
