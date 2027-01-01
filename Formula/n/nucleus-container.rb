class NucleusContainer < Formula
  desc "Lightweight OCI container runtime for NixOS"
  homepage "https://github.com/sig-id/nucleus"
  url "https://github.com/sig-id/nucleus/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "89750d5b463d31ef2f9d2934b2df928f3a251969c9972b57d1ae1a4867e5f13a"
  license "Apache-2.0"
  head "https://github.com/sig-id/nucleus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f7337095031811b7fc849976f7ebe9dc96ffee3c5dc4ff9326d0c6a25f1fa0c5"
    sha256 cellar: :any, arm64_linux:  "986bfb9c4db09fa9e09197691c96521b66d4443956749d5fb257b0c9bcec9a7a"
    sha256 cellar: :any, x86_64_linux: "f025a5780fe8af3f0ba48a853800f6ff8b5051ad47c856783e96ad911155eff5"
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
