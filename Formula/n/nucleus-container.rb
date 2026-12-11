class NucleusContainer < Formula
  desc "Lightweight OCI container runtime for NixOS"
  homepage "https://github.com/sig-id/nucleus"
  url "https://github.com/sig-id/nucleus/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "75d5971bfbdd35b4e9bafd7de65968e109ca180950765b0fc76299495f9afbed"
  license "Apache-2.0"
  head "https://github.com/sig-id/nucleus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "690ea61ea21017e48abb8e5755b02684717e8d15ee3582c0f8065783121900ba"
    sha256 cellar: :any, arm64_linux:  "2a309997acd01366bfe827ac38e0d161e3014392852fc86b641003e540160fb6"
    sha256 cellar: :any, x86_64_linux: "92237392f32f90c9923292e9ad830b64b2994b0082ab36ab1c21e52e1ecfed9e"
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
