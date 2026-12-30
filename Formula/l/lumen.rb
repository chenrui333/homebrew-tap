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
    manifest_sha256 "365b2f56a2523ab5c8b211c231784a6858bf53093673250f83d8c8d2738e3847"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9da727546e11e5ae3cef54b621ec4bf1a371add19c3f53eaea45402e9a722264"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "895eba4575d0daf8582adfc15c9b58ba20399d49b9d86f3bbaf173a20cf44d50"
    sha256 cellar: :any,                 arm64_linux:   "8a7cc2ff1de22ae67d2b59ff39d0a74d7b00bb53e3df57382ed87c5bdfd1afba"
    sha256 cellar: :any,                 x86_64_linux:  "100d47475954b8d51c7c3aead1e7b9b70923d85ee7f7bedef1ca562eabe3a09a"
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
