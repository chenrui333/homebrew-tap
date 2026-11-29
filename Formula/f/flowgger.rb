class Flowgger < Formula
  desc "Fast data collector in Rust"
  homepage "https://github.com/awslabs/flowgger"
  url "https://static.crates.io/crates/flowgger/flowgger-0.3.3.crate"
  sha256 "6fe2398084c8a90f3f58637e2254b14c9c4377597cc6520431e1bf9c1e279389"
  license "ISC"
  head "https://github.com/awslabs/flowgger.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f3be8a70c27b0cb7be051390bfc969728593a5a1160694418894f228c1cbd383"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "17f411a34b26ddd946873a160213442c5b078619d5d597f1154a3f5055d6ace1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "54fa8446c762f4233d9157d24a9f60fa6a95676953dd8e70a7fcb18b0abebcde"
    sha256 cellar: :any,                 arm64_linux:   "b302f152311c382dffa48d7778649716b6e45d70ef5d49bda6eac57836faaa3f"
    sha256 cellar: :any,                 x86_64_linux:  "5d7152a8e9ac9a2c7a356d79cb848aee8843e14b38e15e6b937a84563919b272"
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
