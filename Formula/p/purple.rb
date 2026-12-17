class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.35.2.tar.gz"
  sha256 "0dff7194e9329bbac12f09f633c38bd877ef94cd5474ae6e765e17aa94fed5c5"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f2efff3db008a7e7cb24a6432bd0dd1f70139da16da9a806cef1fa647a12ab6f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d61ae8e009115979a6a0d6941ff4ec17ad024e9235903b0a4f95f975a3908717"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b5dc8e7dd747d8db63d2ba72d328d904928382d363e336505be01c7a70060857"
    sha256 cellar: :any,                 arm64_linux:   "440c8338db8c67538d2834d9e13d82659dbeb87d76f52b4052417ee30ac60bc8"
    sha256 cellar: :any,                 x86_64_linux:  "aecb7de0b17e8a0dcdf72428b9fd576ec9bcb7e7fa1e1e43a8962a5b8a186c05"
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
