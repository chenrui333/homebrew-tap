class Seastar < Formula
  desc "MCP server for Swagger/OpenAPI endpoints"
  homepage "https://github.com/nonscalar/Seastar"
  license "GPL-3.0-or-later"
  revision 3

  stable do
    url "https://github.com/nonscalar/Seastar/archive/refs/tags/v0.1.0-alpha.1.tar.gz"
    sha256 "15973e69b828236deddeae7be853ae9aefd9311480ae6dee1ef351d54c1af3c1"

    depends_on "openssl@4"

    # Build the release with Rust bindings that support OpenSSL 4.
    patch :DATA
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "da4a03d68db2e6a7fa9cc65377cb25c47e49a150e50febbe39a132cb2cadef2b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6234f195c161aa60b005cb7d5cabc77da31939aba6e2e2cb8289c3d13309431f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f803ad5021cbdc419c5c958b33a38d6a5bbd1b9c84bde0a208ff8e4d0d9d4a06"
    sha256 cellar: :any,                 arm64_linux:   "de17df6d0023b2fcffddfc0ef7d95a15ec254738e6b30345f32edd2d8a7db90f"
    sha256 cellar: :any,                 x86_64_linux:  "0f25356fa864497945f0d1687c06102123814bbef67078a6d157461866df92ab"
  end

  head do
    url "https://github.com/nonscalar/Seastar.git", branch: "main"

    # HEAD locks openssl-sys 0.9.109, which rejects OpenSSL 4.
    # TODO: Use OpenSSL 4 when HEAD updates to compatible bindings: https://github.com/rust-openssl/rust-openssl/pull/2591
    depends_on "openssl@3"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  depends_on "libgit2@1.9" # libgit2-sys 0.18 needs libgit2 1.9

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
    require "utils/linkage"

    # Dependencies are cloned by libgit2. This one has no Seastar.toml, so the build stops before it needs a compiler.
    system "git", "init", "--quiet", "hops"
    (testpath/"hops/hops.c").write "int hops;"
    system "git", "-C", "hops", "add", "hops.c"
    system "git", "-C", "hops", "commit", "--quiet", "--message", "hops"
    (testpath/"app/Seastar.toml").write <<~TOML
      [package]
      project_name = "app"
      compiler = "cc"

      [options]

      [dependencies]
      hops = "#{testpath}/hops"
    TOML
    cd("app") { assert_match "Failed to read config file!", shell_output("#{bin}/seastar build", 1) }
    assert_equal "int hops;", (testpath/"app/deps/hops/hops.c").read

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

    library = formula_opt_lib("libgit2@1.9")/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"seastar", library),
           "No linkage with libgit2! Cargo is likely using a vendored version."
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
