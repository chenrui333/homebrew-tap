class Flowgger < Formula
  desc "Fast data collector in Rust"
  homepage "https://github.com/awslabs/flowgger"
  url "https://static.crates.io/crates/flowgger/flowgger-0.3.2.crate"
  sha256 "1632216db85102f900fdcffca6cac777b298dd0ce1d890a0646309dd411bda75"
  license "ISC"
  revision 1
  head "https://github.com/awslabs/flowgger.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "798594a0f1c2870770b866067d00cc1e93d1a5f97ddaaae998f290e55c032ad3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "898ab1249618d47e220e14089840815179c39f89f410d31a16995504aaa79008"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "18883f2bb543d874ea10b3c82fa02b6ae34642231f717a4b37578d90880cddbc"
    sha256 cellar: :any,                 arm64_linux:   "647e0f7cf7d0bf3e691c96eb6e5696264ad5db5f5335f9f0445afaecb1b2fe96"
    sha256 cellar: :any,                 x86_64_linux:  "9575d42761f8bab06afe78ec5381297e1afbd71691f662090f8cdb9dfc7552de"
  end

  depends_on "capnp" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  deny_network_access!

  def fetch
    # The published lockfile predates OpenSSL 4; update only the bindings.
    system "cargo", "update", "--package", "openssl", "--precise", "0.10.82"

    # TODO: Remove once the published lockfile includes the Redis inference fix.
    # https://github.com/redis-rs/redis-rs/pull/2072
    system "cargo", "update", "--package", "redis", "--precise", "0.21.8" unless build.head?

    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    ENV["OPENSSL_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args
  end

  test do
    require "utils/linkage"

    assert_match version.to_s, shell_output("#{bin}/flowgger --version")

    [
      formula_opt_lib("openssl@4")/shared_library("libcrypto"),
      formula_opt_lib("openssl@4")/shared_library("libssl"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"flowgger", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
