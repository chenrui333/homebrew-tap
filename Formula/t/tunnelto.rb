class Tunnelto < Formula
  desc "Expose your local web server to the internet with a public URL"
  homepage "https://github.com/agrinman/tunnelto"
  url "https://github.com/agrinman/tunnelto/archive/d497594d8541655d69c6bab441285712c436ec4b.tar.gz"
  version "0.1.18"
  sha256 "b18603bc49129fdf3d7d64d0e832a932a7e1775ab374d6efbac9379e30268a5c"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9a01859f688dc51c6f01dcb782c54164c2de26765ad860ed7d9637d4280842e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "15ac13136d580b12fca01ed0494b4ca32c37b2cab255036ef506ba3b72374dde"
    sha256 cellar: :any,                 arm64_linux:   "7fc12dd35fba83deb08bc9d8462e7f62d4971a98813f63f6c942f945558bc8bf"
    sha256 cellar: :any,                 x86_64_linux:  "db16f38e804b535d9039021ce2782589d8166c40963e1f2da912e6991d841b84"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  # Keep the native TLS bindings reproducible with OpenSSL 4.
  patch do
    file "patches/tunnelto/0.1.18-rust-openssl-lock.patch"
    type :unofficial
    resolves "https://github.com/rust-openssl/rust-openssl/pull/2711"
  end

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "tunnelto")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tunnelto --version")

    output = shell_output("#{bin}/tunnelto --not-a-real-option 2>&1", 1)
    assert_match "not-a-real-option", output
  end
end
