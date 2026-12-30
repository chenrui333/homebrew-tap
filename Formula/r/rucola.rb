class Rucola < Formula
  desc "Terminal-based Markdown note manager"
  homepage "https://github.com/Linus-Mussmaecher/rucola"
  license "GPL-3.0-only"
  revision 1
  head "https://github.com/Linus-Mussmaecher/rucola.git", branch: "main"

  stable do
    url "https://github.com/Linus-Mussmaecher/rucola/archive/refs/tags/v0.10.0.tar.gz"
    sha256 "afe89fbd51832fa69851b3f0a775f470326f3d583224c2b229a2e0ee49accbf8"

    # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c350c23030025b9796b34f7c0bedd611162b168796554869f89f6c1880eb2f7c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1d9189fd63cef2c8fb7ea7db47c434736fe031edf046611c31c9fc6462051a2e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9f5716bd94904ffb92bbb6f535ae13596c857093aeef089b8d8731079a070ef6"
    sha256 cellar: :any,                 arm64_linux:   "f6bd3abe7091c734933c774e36898b109e5cd50aa5b918e84e82969d3fededa0"
    sha256 cellar: :any,                 x86_64_linux:  "1e40b5bad91d585e0f604153835c3813f13f5c51a01c7a378aa299657918404d"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # libgit2-sys 0.18 needs libgit2 1.9
  depends_on "libssh2"
  depends_on "oniguruma"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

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
    require "utils/linkage"

    assert_match version.to_s, shell_output("#{bin}/rucola --version")

    # Notes are converted to HTML while the vault is indexed.
    (testpath/"vault/Brewnote.md").write "# Shopping\n\nBuy *hops*.\n"
    output = +""
    # The select screen marks a vault with untracked files in a Git repository.
    system "git", "init", "--quiet", "vault"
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
    assert_match "Git !", output
    html = (testpath/"vault/.html/brewnote.html").read
    assert_match "<title>Brewnote</title>", html
    assert_match "<p>Buy <em>hops</em>.</p>", html

    library = formula_opt_lib("libgit2@1.9")/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"rucola", library),
           "No linkage with libgit2! Cargo is likely using a vendored version."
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
