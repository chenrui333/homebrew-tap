class Clauth < Formula
  desc "Multi-account manager and usage monitor for Claude Code"
  homepage "https://github.com/uwuclxdy/clauth"
  url "https://github.com/uwuclxdy/clauth/archive/refs/tags/v0.20.1.tar.gz"
  sha256 "eae9be00414a946ebadf780196629a378bdb657781c31ef0b33e68c23aed5aa7"
  license "MIT"
  head "https://github.com/uwuclxdy/clauth.git", branch: "mommy"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7012c12b94324cad47d44b7ed8d788421e8a116e4145e21a66a6a1e2eb73582f"
    sha256               arm64_tahoe:   "ec040494569d1340fc18a468cd050670e2ca8d5c1c88c0a623ab5f7bc0f74ef9"
    sha256               arm64_sequoia: "b45ea7db214a60863a43aec17604742d61dd0a37c4443de543f45109be86efb4"
    sha256 cellar: :any, arm64_linux:   "53d45a70e54ec19eddf8f7d9e8d2897785186e6ff939be14246f9a46c7f85831"
    sha256 cellar: :any, x86_64_linux:  "d41dcb23083a81e06cffa441f41f34679caf04d8fe0c954cce9eb58487b88f59"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Homebrew manages upgrades, so disable the background self-updater.
    inreplace "src/update.rs", 'env::var(NO_UPDATE_ENV).as_deref() != Ok("1")', "false"

    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"clauth", "completions")
  end

  service do
    run [opt_bin/"clauth", "daemon", "--standby"]
    keep_alive true
    log_path var/"log/clauth.log"
    error_log_path var/"log/clauth.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/clauth --version")
    assert_match "no accounts yet. add one with `clauth login <name>`.", shell_output("#{bin}/clauth list")
    assert_empty JSON.parse(shell_output("#{bin}/clauth jobs --json"))
  end
end
