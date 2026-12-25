class Impala < Formula
  desc "TUI for managing Wi-Fi through iwd"
  homepage "https://github.com/pythops/impala"
  url "https://github.com/pythops/impala/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "af476be1c36be1c60fbc629f281e7c32aaece704db77b96c7ecd40fb87e0f1a7"
  license "GPL-3.0-only"
  head "https://github.com/pythops/impala.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "80665de4c05ec87c347e7254594a5b98b379cf0f4150011e97e98c28b64cf15a"
    sha256 cellar: :any, arm64_linux:  "c581506c39c943899f456fd36f16badad2776777c5ef888ea7f5b334490e6737"
    sha256 cellar: :any, x86_64_linux: "4aee047c7de46164bb4da511933ef362804d126d1e9fc4b3b5763ec9fa464002"
  end

  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/impala --version")

    # Hosts without rfkill support fail before the configuration is read.
    ENV["XDG_CONFIG_HOME"] = testpath
    (testpath/"impala/config.toml").write "switch = 1\n"
    output = shell_output("#{bin}/impala 2>&1", 1)
    assert_match(/Invalid config at|\(os error \d+\)/, output)
    refute_match "panicked", output
  end
end
