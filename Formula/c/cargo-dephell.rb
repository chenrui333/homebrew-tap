class CargoDephell < Formula
  desc "Tool to analyze the third-party dependencies"
  homepage "https://github.com/mimoo/cargo-dephell"
  url "https://github.com/mimoo/cargo-dephell/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "1daf63aa21dbdeb7658ab8712dd0826feaf11367a107ec00f17dcad17912f720"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1
  head "https://github.com/mimoo/cargo-dephell.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d5811e592dc7ab07321185e7ebb906c2d8efb4c77d2fb7dd73ca1b65bdc41c3e"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "81b1d2bcde4c31e3cda0a1e90eaa50c3c8352cdc934464b12f1cd5af52a4ea25"
    sha256 cellar: :any_skip_relocation, ventura:       "948a8723dc9db26c05ef5b7808bee886494d58ef1fc1fcac6fef0b208a5d69bb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6b39704dec26178839ba739423b7f8ba5d8950cf5859ca52ff2dd33ea446b111"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => [:build, :test]

  depends_on "libgit2"

  uses_from_macos "curl"

  on_macos do
    depends_on "openssl@4" => :build
  end

  on_linux do
    depends_on "openssl@4"
  end

  # Update the release lockfile for system curl, libgit2 and OpenSSL 4.
  patch do
    file "patches/cargo-dephell/0.5.1-openssl4.patch"
    type :unofficial
    resolves "https://github.com/rust-openssl/rust-openssl/pull/2591"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    ENV["OPENSSL_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"src/main.rs").write <<~RS
      fn main() {}
    RS
    (testpath/"Cargo.toml").write <<~TOML
      [package]
      name = "hello_dephell"
      version = "0.1.0"
      edition = "2021"
    TOML

    json = shell_output("#{bin}/cargo-dephell --manifest-path #{testpath}/Cargo.toml")
    assert_match "\"root_crates\":[\"hello_dephell\"]", json

    # Upstream hardcodes 1.0 in the CLI metadata.
    assert_match "cargo-dephell 1.0", shell_output("#{bin}/cargo-dephell --version")
  end
end
