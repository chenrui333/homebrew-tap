class Lumen < Formula
  desc "Terminal diff viewer and code review tool for Git and Jujutsu"
  homepage "https://github.com/jnsahaj/lumen"
  url "https://github.com/jnsahaj/lumen/archive/refs/tags/v2.32.0.tar.gz"
  sha256 "a066e50d8f2f3484ff6566ae66746ea69badb23497d5085e8aecda4a585af027"
  license "MIT"
  head "https://github.com/jnsahaj/lumen.git", branch: "main"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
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
    assert_match version.to_s, shell_output("#{bin}/lumen --version")

    system "git", "init", "--quiet"
    output = shell_output("#{bin}/lumen draft 2>&1", 1)
    assert_match "diff (staged) is empty", output
    refute_match "panicked", output
  end
end
