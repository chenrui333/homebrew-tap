class Nexus < Formula
  desc "Terminal-based HTTP client for REST and gRPC APIs"
  homepage "https://github.com/pranav-cs-1/nexus"
  license "MIT"
  revision 1

  stable do
    url "https://github.com/pranav-cs-1/nexus/archive/0906a0fd7799058a35adaf58160d5e2027a59e83.tar.gz"
    version "0.2.1"
    sha256 "e5ca698629a915f4b988c8b91d79059c4ac7ff245ef86cbd24235bd96eedf349"

    on_linux do
      depends_on "openssl@4"
    end

    # Build the release with Rust bindings that support OpenSSL 4.
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fb230d984428e293776e6df4d4f841652417cde5951241a09c6ccf9f27b192f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "39d53d0964a111a9f1ec2dd83bc145a6a3f180fcde47fab1b68fa05609030b0d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e8b23002eec6ca9c68f8472b8b071c57db74b03075c802991385962d708d4784"
    sha256 cellar: :any,                 arm64_linux:   "76dc99f49d27bd4eda1c3ade264c4e963900685fcef75355d3ace92705438c61"
    sha256 cellar: :any,                 x86_64_linux:  "10e0ca9fe81ff6ffcfac0533697cf118510b0fb41105cb37355c81b5c75194b6"
  end

  head do
    url "https://github.com/pranav-cs-1/nexus.git", branch: "main"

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
    if OS.mac?
      system "sh", "-c", "printf 'qq' | script -q /dev/null #{bin}/nexus >/dev/null 2>&1"
    else
      system "sh", "-c", "printf 'qq' | script -q -c '#{bin}/nexus' /dev/null >/dev/null 2>&1"
    end
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1359,15 +1359,14 @@
 
 [[package]]
 name = "openssl"
-version = "0.10.75"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "08838db121398ad17ab8531ce9de97b244589089e290a384c900cb9ff7434328"
+version = "0.10.82"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "4de8111e94a56adca7ebfe6c365b6d42f99deb69b74b6becacd4204e2f193aa2"
 dependencies = [
  "bitflags 2.10.0",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -1391,9 +1390,9 @@
 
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
