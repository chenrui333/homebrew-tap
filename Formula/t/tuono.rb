class Tuono < Formula
  desc "Superfast fullstack React framework"
  homepage "https://tuono.dev/"
  url "https://github.com/tuono-labs/tuono/archive/refs/tags/v0.19.7.tar.gz"
  sha256 "e74a90396d220302a55b378913467f09b717f5157e12201d0da3d120cfcde08b"
  license "MIT"
  revision 1
  head "https://github.com/tuono-labs/tuono.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8f00d7f1d9c1b2f6a8d742bcfea59658c63b44331cbf94e075bb53a539aa239c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f9cb3287128c06b89c6a8d12089fc62ba7c981184373894cb7bda94fb5d3227b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2703991b19e4207a26b9ebc7d16763d2838e041f75ed8d600ad1209f0a19e5e1"
    sha256 cellar: :any,                 arm64_linux:   "aa3286ec9d56a22de50d5563247472a78f2e841d4797a7cc9694dce514012a5a"
    sha256 cellar: :any,                 x86_64_linux:  "ba39e42cf2d812679381f3a1d7ab2ef25db56162016fdbcf8dcb80a7371e8757"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    # Upstream does not commit Cargo.lock; resolve once during fetch so the build stays offline.
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/tuono")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tuono --version")

    # `tuono new` downloads templates from GitHub; exercise the offline Rust codegen instead.
    assert_match "Cannot find tuono.config.ts", shell_output("#{bin}/tuono build 2>&1", 1)

    (testpath/"tuono.config.ts").write "export default {}\n"
    (testpath/"src/routes/index.tsx").write "export default function Index() { return <h1>hi</h1> }\n"
    assert_match "Rust build successfully finished", shell_output("#{bin}/tuono build --no-js-emit")
    assert_match "axum::Router", (testpath/".tuono/main.rs").read
  end
end
