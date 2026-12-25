class Tuptime < Formula
  include Language::Python::Shebang

  desc "Report historical and statistical system uptime across restarts"
  homepage "https://github.com/rfmoz/tuptime"
  url "https://github.com/rfmoz/tuptime/archive/refs/tags/5.2.7.tar.gz"
  sha256 "6eb374c57ebc3ddbbcfdd5a6f59761b9b1af0a15793fe468e6cad952760b5e39"
  license "GPL-2.0-or-later"
  head "https://github.com/rfmoz/tuptime.git", branch: "master"

  depends_on "python@3.15"

  deny_network_access!

  def install
    # Keep the database in Homebrew's var directory, which is writable without root.
    inreplace %w[src/tuptime src/man/tuptime.1], "/var/lib/tuptime", var/"lib/tuptime"
    inreplace "src/launchd/tuptime-wrapper", "/usr/local/bin/tuptime", opt_bin/"tuptime"
    rewrite_shebang detected_python_shebang, "src/tuptime"

    bin.install "src/tuptime"
    man1.install "src/man/tuptime.1"
    libexec.install "src/launchd/tuptime-wrapper"
    chmod 0755, [bin/"tuptime", libexec/"tuptime-wrapper"]
  end

  # Registers the startup, updates the database every five minutes and records a graceful shutdown.
  service do
    run opt_libexec/"tuptime-wrapper"
    keep_alive true
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tuptime --version")

    system bin/"tuptime", "--quiet", "--file", "tuptime.db"
    output = shell_output("#{bin}/tuptime --no-update --csv --file tuptime.db")
    assert_match '"System startups","1"', output
    assert_match '"System shutdowns","0 ok"', output
  end
end
