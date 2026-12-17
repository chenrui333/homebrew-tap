class NucleusContainer < Formula
  desc "Lightweight OCI container runtime for NixOS"
  homepage "https://github.com/sig-id/nucleus"
  url "https://github.com/sig-id/nucleus/archive/refs/tags/v0.9.2.tar.gz"
  sha256 "6fef6a228d4d8af1c07814b924a51fba9d6707321b236c3610ede557b937de6c"
  license "Apache-2.0"
  head "https://github.com/sig-id/nucleus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6568dbf928b6d55bcb29fbb3cecf65c536082bad63bf360d821d289eca4c28ec"
    sha256 cellar: :any, arm64_linux:  "97af8e2eeb450cf045be70b93ed3d7401ce8cda5dcb535b93f253e18c2ae7ea1"
    sha256 cellar: :any, x86_64_linux: "ce09673d3a408a86edeafa390dc2debee296d798bb511a59e741b3de086bb2db"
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
