class Luvus < Formula
  desc "Mission control for AI coding agents"
  homepage "https://luvus.dev"
  url "https://github.com/RizRiyz/luvus/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "4ee399fbae7d5f06f80809b61ac8babb05c6222d660b3bfb425f9eee6b12ad39"
  license "Apache-2.0"
  head "https://github.com/RizRiyz/luvus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "43f6b91aa1aba1a771553a0e91a860326d8024e1dc7efe021dc17954f1f50435"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9be24cb119557bca4950a21433425468f31242081927dac45ec32c01687a5c0b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "468208c8b02ff57bd9f6123a5dd8e09cbbb87289d78ed6385b1ad9ff6eba2a5a"
    sha256 cellar: :any,                 arm64_linux:   "3fcdc84df9b6ded933ecd7a9b80383f0eda1fb44cc210d52766686dae8d8ab0a"
    sha256 cellar: :any,                 x86_64_linux:  "da8dd18a5fd908223078c0dbeebe5bf0b4170643934482f5325e9b3c70683ff3"
  end

  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "bash"
  depends_on "coreutils"
  depends_on "gh"
  depends_on "openssh"
  depends_on "sqlite"

  on_linux do
    depends_on "procps"
  end

  # Cargo and npm fetch dependencies while compiling the terminal and embedded web UI.
  allow_network_access! :build

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    cd "web" do
      system "npm", "ci"
      system "npm", "run", "build:native"
    end
    system "cargo", "install", *std_cargo_args
  end

  service do
    # Bare server is upstream's foreground Unix-IPC role, not the attaching TUI.
    run [opt_bin/"luvus", "server"]
    keep_alive true
    log_path var/"log/luvus.log"
    error_log_path var/"log/luvus.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/luvus --version")
    output = JSON.parse(shell_output("#{bin}/luvus session stop ../outside --json", 1))
    assert_equal "invalid_session_name", output.fetch("error").fetch("code")
  end
end
