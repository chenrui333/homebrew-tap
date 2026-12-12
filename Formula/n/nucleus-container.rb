class NucleusContainer < Formula
  desc "Lightweight OCI container runtime for NixOS"
  homepage "https://github.com/sig-id/nucleus"
  url "https://github.com/sig-id/nucleus/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "b16ac1531302639ec8a60f9155beedd0e2d1c322168e25308c4e8eca74c083f1"
  license "Apache-2.0"
  head "https://github.com/sig-id/nucleus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "924f6e3008c069883822c329f02cc1e32ad481b8d561f79d50f477d38ee92be1"
    sha256 cellar: :any, arm64_linux:  "3b1cfd085c2abd678c99883e697a7f20d34b68bc017cbdca15df20bc1c881748"
    sha256 cellar: :any, x86_64_linux: "610859412bcdbf550d26b3bb4c1997f04f40b34a195eb97db8ea4252b2d0136a"
  end

  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output = shell_output("#{bin}/nucleus seccomp generate #{testpath}/missing.ndjson 2>&1", 1)
    assert_match "Failed to open trace file", output
  end
end
