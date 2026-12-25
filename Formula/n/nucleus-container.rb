class NucleusContainer < Formula
  desc "Lightweight OCI container runtime for NixOS"
  homepage "https://github.com/sig-id/nucleus"
  url "https://github.com/sig-id/nucleus/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "5d4a174b25281a2b8adaa33442e02bbd3ed800254a7f01ffbf9c8beeb603cd84"
  license "Apache-2.0"
  head "https://github.com/sig-id/nucleus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0a13f8e5ea5a0fabde8b15e9c5417823e81d657a67f1884bbac3472265f0b5b4"
    sha256 cellar: :any, arm64_linux:  "a737b2c53602dc45edaf789ea6a42c5649bff82c9a2245f182de92b46bd1a0fc"
    sha256 cellar: :any, x86_64_linux: "025d49e12cabeaea478ce53f46b872de3742af5d12824c6e2154284e19f2aac3"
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
