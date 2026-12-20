class Purple < Formula
  desc "Terminal SSH config manager and cockpit for your servers"
  homepage "https://github.com/erickochen/purple"
  url "https://github.com/erickochen/purple/archive/refs/tags/v3.39.0.tar.gz"
  sha256 "823a6a0606d341d5293006f1480ac889810bb8108ac90e75187f8a0079892915"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8a4f11f4bda114a2121c3fe6adfc6c058f5d392b43bfbc3dd27d8e34cf3da25b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "506135c48a05c86af2ba999fb630c58d5659a5b8f2495c4f7e9d7141846e9ef8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ec2913a3267c1411be8563e8d7462bb66a9c9146fb7acab6bbeeae943dd25398"
    sha256 cellar: :any,                 arm64_linux:   "0239de5422cb437682005b924049b1d4d52298b84ab17959451456fa969892e9"
    sha256 cellar: :any,                 x86_64_linux:  "01e3fecd7ca924fd76de1e8d51d3af3e5510a7920bbd9a95c565632359cca279"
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
