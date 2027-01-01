class Luvus < Formula
  desc "Mission control for AI coding agents"
  homepage "https://luvus.dev"
  url "https://github.com/RizRiyz/luvus/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "4ee399fbae7d5f06f80809b61ac8babb05c6222d660b3bfb425f9eee6b12ad39"
  license "Apache-2.0"
  head "https://github.com/RizRiyz/luvus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "652983c23af6e14d3da703944176a4c1f6ace50005d0091f39d576309fb6dd42"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a689a3fb659b0f61779dd4b4437b1f5cd0c2d95f7303ce4068b355b12fbed470"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a60d73ffa83e89c458bbfae2b2198146ea625df7848d83e4e707c72751bd74dc"
    sha256 cellar: :any,                 arm64_linux:   "84134d9b34840f72d999ed4bc2a0b186719cbf6681c77274b0025fba3e826a5d"
    sha256 cellar: :any,                 x86_64_linux:  "b051298246ce85ac470f111a0612ec40592c1cf4190e247ba908279025a1c4e4"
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
