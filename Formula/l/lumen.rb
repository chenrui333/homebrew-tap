class Lumen < Formula
  desc "Terminal diff viewer and code review tool for Git and Jujutsu"
  homepage "https://github.com/jnsahaj/lumen"
  url "https://github.com/jnsahaj/lumen/archive/refs/tags/v2.32.0.tar.gz"
  sha256 "a066e50d8f2f3484ff6566ae66746ea69badb23497d5085e8aecda4a585af027"
  license "MIT"
  revision 1
  head "https://github.com/jnsahaj/lumen.git", branch: "main"

  # Ignore tags like `untagged-c1642d74625a23dfc315`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9a4cd6cef4b602213c123c01a6257936e9cc4ab75b8d4c4c1c6b0f8d35ec8c00"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "da08dbe49900eed9c4f00becbe52ab76ef884a0eea1a353ba3081ca589a2284b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "165386b043b6d9f2297c3be80aa9442055e7a62f8d3c4ed192426160fabfc91e"
    sha256 cellar: :any,                 arm64_linux:   "b62883673fe237cd9bf7da9b00bf4c37799681b4a11887eb708972c9e937fcf6"
    sha256 cellar: :any,                 x86_64_linux:  "495f347628f08eabfac51b75b1d9cd8e7f6752612b9f7ea2e8dc3a9b9f87b7b5"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # libgit2-sys 0.18 needs libgit2 1.9
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Use Rust bindings compatible with system OpenSSL 4.
  patch do
    url "https://github.com/jnsahaj/lumen/commit/2125716fc9b264790028bc98cf9bfcf26c1fad5d.patch?full_index=1"
    sha256 "a72cb4b2cc35401c3bd76c8bb8aabab46826fcc9695ed553cd94a90da4b92c25"
    type :unofficial
    resolves "https://github.com/jnsahaj/lumen/pull/220"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["OPENSSL_NO_VENDOR"] = "1"
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "utils/linkage"

    assert_match version.to_s, shell_output("#{bin}/lumen --version")

    system "git", "init", "--quiet"
    output = shell_output("#{bin}/lumen draft 2>&1", 1)
    assert_match "diff (staged) is empty", output
    refute_match "panicked", output

    library = formula_opt_lib("libgit2@1.9")/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"lumen", library),
           "No linkage with libgit2! Cargo is likely using a vendored version."
  end
end
