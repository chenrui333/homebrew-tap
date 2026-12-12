class NucleusContainer < Formula
  desc "Lightweight OCI container runtime for NixOS"
  homepage "https://github.com/sig-id/nucleus"
  url "https://github.com/sig-id/nucleus/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "b16ac1531302639ec8a60f9155beedd0e2d1c322168e25308c4e8eca74c083f1"
  license "Apache-2.0"
  head "https://github.com/sig-id/nucleus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fa11fe26da492d59d09b5016f51239c7282b1af7e8c7b84c20397236f1bd178b"
    sha256 cellar: :any, arm64_linux:  "8b3860beec5f221493e7be6e1a0864a44f59fc99bed1753eddc613c4fdb9efe1"
    sha256 cellar: :any, x86_64_linux: "0e2cd10b5f520fee8e50248c07c3f3c5cf70747e80380f299bce3dfdc55c7917"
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
