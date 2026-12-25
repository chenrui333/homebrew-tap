class Adguardian < Formula
  desc "Terminal traffic monitor and statistics for AdGuard Home"
  homepage "https://github.com/Lissy93/AdGuardian-Term"
  url "https://github.com/Lissy93/AdGuardian-Term/archive/refs/tags/1.8.0.tar.gz"
  sha256 "243da5db4d751cd5e30a5848a8aa07342886409039d03156c883e59f06fdb8a0"
  license "MIT"
  head "https://github.com/Lissy93/AdGuardian-Term.git", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Work around superenv breaking aws-lc-sys `-O0` needed to build CPU Jitter RNG
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    args = %w[--adguard-ip 127.0.0.1 --adguard-port 1 --adguard-username brew --adguard-password secret]
    output = shell_output("#{bin}/adguardian #{args.join(" ")} 2>&1", 1)
    assert_match "ADGUARD_USERNAME is set to brew", output
    assert_match "ADGUARD_PASSWORD is set to ******", output
    assert_match "Could not reach AdGuard at 127.0.0.1:1 after 3 attempts", output
    refute_match "panicked", output
  end
end
