class Seastar < Formula
  desc "MCP server for Swagger/OpenAPI endpoints"
  homepage "https://github.com/nonscalar/Seastar"
  license "GPL-3.0-or-later"
  revision 2

  stable do
    url "https://github.com/nonscalar/Seastar/archive/refs/tags/v0.1.0-alpha.1.tar.gz"
    sha256 "15973e69b828236deddeae7be853ae9aefd9311480ae6dee1ef351d54c1af3c1"

    depends_on "openssl@4"

    # Build the release with Rust bindings that support OpenSSL 4.
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a3a4f07b1288d1a29f61443f8b1cb53af655583c4ab93ec826914fc32d94dfc4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "175cc7aa7cc421288925b7668970f7e7010664fe7aa98f097fcf269244bdc7f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b6dbfbf4f54b6b7befbca62136dc2127c6d6ba85b46fa72c9ff3d3fdb25e3722"
    sha256 cellar: :any,                 arm64_linux:   "933e7d6ae4e9174bb00d87c19623c8991493580c9c6fc596c7fe22ef592e1aff"
    sha256 cellar: :any,                 x86_64_linux:  "b19b75afa90af5ba9e67741a63bb7148b82aa737d10149fb203b07201a9647aa"
  end

  head do
    url "https://github.com/nonscalar/Seastar.git", branch: "main"

    # HEAD locks openssl-sys 0.9.109, which rejects OpenSSL 4.
    # TODO: Use OpenSSL 4 when HEAD updates to compatible bindings: https://github.com/rust-openssl/rust-openssl/pull/2591
    depends_on "openssl@3"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  depends_on "libgit2"

  # `seastar new` clones templates into ~/.seastar/templates at runtime; the test supplies a pinned copy instead.
  resource "seastar-templates", :test do
    url "https://github.com/nonscalar/seastar-templates/archive/d2294c864ba7d9ce63ed78c3b97ae010304fc508.tar.gz"
    sha256 "e49af3c8d3de1a47ac3026f036446e33f4a9adbe361080366a4dcf5b86cf2c73"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = formula_opt_prefix(build.head? ? "openssl@3" : "openssl@4")
    ENV["OPENSSL_NO_VENDOR"] = "1"

    # Upstream renamed its account, and anybody can register the old name that `seastar new` clones from.
    inreplace "src/templater.rs", "https://github.com/AI314159/seastar-templates.git",
                                  "https://github.com/nonscalar/seastar-templates.git"

    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"templates").install resource("seastar-templates")
    # Stands in for `git clone --depth 1 <address> <directory>`: saves the address and supplies the pinned templates.
    (testpath/"bin/git").write <<~SH
      #!/bin/sh
      echo "$4" >"#{testpath}/address"
      cp -R "#{testpath}/templates/." "$5"
    SH
    chmod 0755, testpath/"bin/git"
    ENV.prepend_path "PATH", testpath/"bin"

    output = shell_output("#{bin}/seastar new --language c test_project 2>&1")
    assert_match "Initialized binary package 'test_project'", output
    assert_equal "https://github.com/nonscalar/seastar-templates.git", (testpath/"address").read.chomp
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -505,9 +505,9 @@
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.109"
-source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "90096e2e47630d78b7d1c20952dc621f957103f8bc2c8359ec81290d75238571"
+version = "0.9.118"
+source = "registry+https://github.com/rust-lang/crates.io-index"
+checksum = "19c413d6ec9ebaf5e1c829d355cb3e9f783778d700f135be0921d52fce3c60ae"
 dependencies = [
  "cc",
  "libc",
