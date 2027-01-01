class Clauth < Formula
  desc "Multi-account manager and usage monitor for Claude Code"
  homepage "https://github.com/uwuclxdy/clauth"
  url "https://github.com/uwuclxdy/clauth/archive/refs/tags/v0.20.1.tar.gz"
  sha256 "eae9be00414a946ebadf780196629a378bdb657781c31ef0b33e68c23aed5aa7"
  license "MIT"
  head "https://github.com/uwuclxdy/clauth.git", branch: "mommy"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3a3fd313a7794e413ee6ddd9b108e8e30f077d2e258bce62d644cfd6fe90d73a"
    sha256               arm64_tahoe:   "f5ca56ec9ebe783972892729d7de61d4fe1e3b208a2520fc1a2ca65b94283142"
    sha256               arm64_sequoia: "f1e021a59969434c394538c42ee20f4839504c5bd5d3836eb380c5c848c3cd33"
    sha256 cellar: :any, arm64_linux:   "a9960779fb0b38278fdc4d2e47f1446ed2b431e754c5d33ef505bc09c2834d2b"
    sha256 cellar: :any, x86_64_linux:  "1b1d5399e57e54602f19bc8b5ec3f84641ac57a6d8e84db1b9e039017d7eb099"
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
