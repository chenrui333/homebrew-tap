class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.37.0.tar.gz"
  sha256 "64830ac94f6d39da87e81bdcac041b8aca3c43b9d5dd60fcad3ee9fe9de7c4f4"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2f690bebbe0984fc8757f04c8b8b209db20d339c0dc46a06ed6499152939df21"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "677bab5f19f364cf366e4ea48591457c3511be79d2995c35c2e2f11e11889e42"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4ee4fdea5a1d31564cb0b56bd3170a9f7d960d81f2e21363cdbf8980f41daec8"
    sha256 cellar: :any,                 arm64_linux:   "d880fa354bf1fcd69e3c9eba02d16bdbfb484058f7cd694fe59821b7a7fc8208"
    sha256 cellar: :any,                 x86_64_linux:  "0da2ba869a7db6a7b1c514a26ee08da51a94280bd52fc8c80e9f521edb95c3b2"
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
