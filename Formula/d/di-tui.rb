class DiTui < Formula
  desc "Simple terminal UI player for di.fm"
  homepage "https://github.com/acaloiaro/di-tui"
  url "https://github.com/acaloiaro/di-tui/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "8f1048f59a11f3eedbf444b3e1595d33b4c6321230c5227dbbc638e476f30862"
  license "BSD-2-Clause"
  head "https://github.com/acaloiaro/di-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "24cc65328b4301233bd56f1be20ee565abc6a3fd0a189a402f9a17ecefe84e30"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bd768a2a51f8df08a93e73e47ce50910d90644157532c9c0275a16c627aadf5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bd768a2a51f8df08a93e73e47ce50910d90644157532c9c0275a16c627aadf5e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1a1a1ca0301ab4592b7cbaf7902c65a2c2a29c48d4a33ee9a2c64985aef3b652"
    sha256 cellar: :any,                 x86_64_linux:  "dc2c8a870b82ed11ff055b158a3d0061533404964f6f363eb9356c6b07a74876"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/di-tui --version")
    output = shell_output("#{bin}/di-tui --not-a-real-flag 2>&1", 2)
    assert_match "not-a-real-flag", output
  end
end
