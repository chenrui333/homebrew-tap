class WikiTui < Formula
  desc "TUI for Wikipedia"
  homepage "https://github.com/Builditluc/wiki-tui"
  license "MIT"
  revision 1

  stable do
    url "https://github.com/Builditluc/wiki-tui/archive/refs/tags/v0.9.2.tar.gz"
    sha256 "4f51547c0597ee9d6be9e946a612bfc052f8addd59b01f2bd599b31c3b636004"

    on_linux do
      depends_on "openssl@4"
    end

    # Build the release with Rust bindings that support OpenSSL 4.
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5641b6422e93fb7126a562e23a55b16fa703e6b2f0d2f1de52d44f4a9145d93b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7afa531968e6720d9265f71c5820891811b1bcc5a1ec996481d9d33392f020ba"
    sha256 cellar: :any,                 arm64_linux:   "a43476f6b2e7b0c0f3c3eddb8e3f6ac43a935f0756af687cbcce62b468007ae4"
    sha256 cellar: :any,                 x86_64_linux:  "7b29da06a9c45b1496cbd2832b4760aeeba7666591afa0961dc2f2112d243309"
  end

  head do
    url "https://github.com/Builditluc/wiki-tui.git", branch: "main"

    on_linux do
      # HEAD locks openssl-sys 0.9.111, which rejects OpenSSL 4.
      # TODO: Use OpenSSL 4 when HEAD updates to compatible bindings: https://github.com/rust-openssl/rust-openssl/pull/2591
      depends_on "openssl@3"
    end
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix(build.head? ? "openssl@3" : "openssl@4") if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wiki-tui --version")

    output_log = testpath/"wiki-tui.log"
    pid = if OS.mac?
      spawn "script", "-q", File::NULL, bin/"wiki-tui", [:out, :err] => output_log.to_s
    else
      spawn "script", "-q", "-c", bin/"wiki-tui", File::NULL, [:out, :err] => output_log.to_s
    end
    sleep 2
    Process.kill("TERM", pid)
    Process.wait(pid)
    output = output_log.read
    assert_match "\e[?1049h", output
    refute_match "No such device or address", output
  rescue Errno::ESRCH
    output = output_log.exist? ? output_log.read : ""
    refute_match "No such device or address", output
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1609,15 +1609,14 @@
 
 [[package]]
 name = "openssl"
-version = "0.10.75"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "08838db121398ad17ab8531ce9de97b244589089e290a384c900cb9ff7434328"
+version = "0.10.82"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -1641,9 +1640,9 @@
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.111"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "82cab2d520aa75e3c58898289429321eb788c3106963d0dc886ec7a5f4adc321"
+version = "0.9.118"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
