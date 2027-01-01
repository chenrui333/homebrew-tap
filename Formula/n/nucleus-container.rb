class NucleusContainer < Formula
  desc "Lightweight OCI container runtime for NixOS"
  homepage "https://github.com/sig-id/nucleus"
  url "https://github.com/sig-id/nucleus/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "89750d5b463d31ef2f9d2934b2df928f3a251969c9972b57d1ae1a4867e5f13a"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/sig-id/nucleus.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d1f96ced074c2d169f0b07955b08a29f0ad33bcfa324ded6ea6dd64fa090b71d"
    sha256 cellar: :any, arm64_linux:  "ec774c37ee2e7e4400a48e28b0f3fb5f92151a4f3e347e387eb2ed50d9eda6d0"
    sha256 cellar: :any, x86_64_linux: "58b335de2dd681806a7623a187810eba7768d52ea392538f21e5d6b07e265ed7"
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
