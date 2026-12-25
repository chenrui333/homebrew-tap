class Rucola < Formula
  desc "Terminal-based Markdown note manager"
  homepage "https://github.com/Linus-Mussmaecher/rucola"
  url "https://github.com/Linus-Mussmaecher/rucola/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "afe89fbd51832fa69851b3f0a775f470326f3d583224c2b229a2e0ee49accbf8"
  license "GPL-3.0-only"
  head "https://github.com/Linus-Mussmaecher/rucola.git", branch: "main"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
  depends_on "libssh2"
  depends_on "oniguruma"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    ENV["OPENSSL_NO_VENDOR"] = "1"
    ENV["RUSTONIG_DYNAMIC_LIBONIG"] = "1"
    ENV["RUSTONIG_SYSTEM_LIBONIG"] = "1"
    system "cargo", "install", *std_cargo_args
    pkgshare.install "default-config"
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/rucola --version")

    # Notes are converted to HTML while the vault is indexed.
    (testpath/"vault/Brewnote.md").write "# Shopping\n\nBuy *hops*.\n"
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/rucola vault") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next if output.exclude?("Brewnote")

          w.write "q"
          break
        end
        loop { output << r.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # macOS cannot reap the child while its output is unread.
      r.close
      w.close
      begin
        Process.wait(pid)
      rescue Errno::ECHILD
        nil
      end
    end
    refute_match "panicked", output
    html = (testpath/"vault/.html/brewnote.html").read
    assert_match "<title>Brewnote</title>", html
    assert_match "<p>Buy <em>hops</em>.</p>", html
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1721,9 +1721,9 @@
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.113"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "ad2f2c0eba47118757e4c6d2bff2838f3e0523380021356e7875e858372ce644"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
