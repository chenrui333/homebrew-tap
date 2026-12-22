class Clauth < Formula
  desc "Multi-account manager and usage monitor for Claude Code"
  homepage "https://github.com/uwuclxdy/clauth"
  url "https://github.com/uwuclxdy/clauth/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "cfe0ae5842fa9f53437beb2e258e4605751b026132f9d266efb726047f5f911b"
  license "MIT"
  head "https://github.com/uwuclxdy/clauth.git", branch: "mommy"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a62257650fdbe55066a4a5503352efa3df4196f205137fef81b7736d04785b7c"
    sha256               arm64_tahoe:   "cdd79e29abbb2a89389351bce4c9bb066dba440af04d42945b4b763b19fbbc9f"
    sha256               arm64_sequoia: "660da6738907fa590269f679b7045f4a3fbc4b79725a24fc9d9d70fee40d41d3"
    sha256 cellar: :any, arm64_linux:   "fe1a350c070c23b5b1145a22efc410818a7482f7c89480be88400f106fa70e14"
    sha256 cellar: :any, x86_64_linux:  "a647f54235cbc7e228dfc18c09ad0c52ca1836771221383c2d61bfb1ece7b788"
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
