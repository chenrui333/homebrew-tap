class Rdmatop < Formula
  desc "Real-time terminal monitor for RDMA network interfaces"
  homepage "https://github.com/uccl-project/rdmatop"
  # The published Cargo source package includes the release's lockfile.
  url "https://static.crates.io/crates/rdmatop/rdmatop-0.1.34.crate"
  sha256 "0055c8d50a3e1a058eb08aab61f03417612747336112c5ac558e8a64103cb117"
  license "Apache-2.0"
  head "https://github.com/uccl-project/rdmatop.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "12146227e339037c784ae2acfb34474a66c969b05811be8406388714f4943f67"
    sha256 cellar: :any, arm64_linux:  "3d1513a2a0f167f337ffe1b322af2d87eda30dfcdf798441a4c673708e4d7620"
    sha256 cellar: :any, x86_64_linux: "c6821587d19b205d580afd3e55b5996348398fb1d54b534aa006e706d8c12ffc"
  end

  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "generate-lockfile" if build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace with a version assertion when available.
    output = shell_output("#{bin}/rdmatop --format json 2>&1", 1)
    assert_match "unsupported format: json", output
    output = shell_output("#{bin}/rdmatop --format csv --output #{testpath}/trace.csv --device none --port 0 2>&1", 1)
    assert_match "port must be positive", output
  end
end
