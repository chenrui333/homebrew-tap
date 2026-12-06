class CcEnhanced < Formula
  desc "Unofficial terminal dashboard for Claude Code usage analytics"
  homepage "https://github.com/melonicecream/cc-enhanced"
  url "https://github.com/melonicecream/cc-enhanced/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "07110940672bb86e2c74c1e265741b8c60d603573f8c7d851dafbeb9f71ed201"
  license "GPL-3.0-or-later"
  revision 1
  head "https://github.com/melonicecream/cc-enhanced.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "aa79e1d06a120b59d43570d7b7d29c24402d26f885e06e128b3a00565943b93d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2433a0e3c5dcf2d96ad49d616cbe054e42a8d460c10f2d5ecc35eabfcace0a9f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "31f1d2e96c9ad8cafbdc5b3178f85532877d31137b1ecf1555323117b4330beb"
    sha256 cellar: :any,                 arm64_linux:   "c67f6c2ee8813a6b68ae1107397c0f61a3847f6f8f556ea5bdd3f918651a6a23"
    sha256 cellar: :any,                 x86_64_linux:  "3ab5ba69679fdbf8bdf5119b6c7aa07945b52a9a7397d13aa68920272df2bd0d"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
    depends_on "zlib-ng-compat"
  end

  # Use Rust bindings that support OpenSSL 4 (rust-openssl/rust-openssl#2591).
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    claude_home = testpath/".claude"
    claude_home.mkpath
    (claude_home/"pricing_cache.json").write <<~JSON
      {
        "models": {},
        "last_updated": #{Time.now.to_i}
      }
    JSON

    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/cc-enhanced") do |r, w, pid|
      Timeout.timeout(15) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("Claude Code Enhanced")

          w.write "q"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("TERM", pid)
        rescue Errno::ESRCH
          nil
        end
      end
    end

    assert_match "Claude Code Enhanced", output
  end
end

__END__
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -808,15 +808,14 @@

 [[package]]
 name = "openssl"
-version = "0.10.73"
+version = "0.10.82"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "8505734d46c8ab1e19a1dce3aef597ad87dcb4c37e7188231769bd6bd51cebf8"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.9.1",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -840,9 +839,9 @@

 [[package]]
 name = "openssl-sys"
-version = "0.9.109"
+version = "0.9.118"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "90096e2e47630d78b7d1c20952dc621f957103f8bc2c8359ec81290d75238571"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
