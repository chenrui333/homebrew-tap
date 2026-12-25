class Dusage < Formula
  desc "Command-line disk usage viewer for space and inodes"
  homepage "https://github.com/mihaigalos/dusage"
  url "https://github.com/mihaigalos/dusage/archive/refs/tags/0.4.1.tar.gz"
  sha256 "6cad5ae5025ce0806b85cde35cc93b910e1aa6221db7e932603ca2791b572a77"
  license "MIT"
  head "https://github.com/mihaigalos/dusage.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cf5065c815cbab34e75f1d7b17e93f83e5d18bdeb97cf3903c8c702398c7abb0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6cf07cf0304b5d2640b45d1867cd67c19ae5490148d5d6a1af9658adc86e4f7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fd874ae0559cbc5d7a931f12559526fd4ed2119b1f9b41265d9fda2c1873d26c"
    sha256 cellar: :any,                 arm64_linux:   "f4b324dc832123aeee9c568f75facdc5dc2bfdc26c44fa8ed9f2945b05f07ea2"
    sha256 cellar: :any,                 x86_64_linux:  "d9c5f96da39eefcce5e990bfe6c2ab6ea23cee5bc751d68e3efde2f6e32bb578"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # TODO: Remove with the next release, the tagged lockfile still has version 0.4.0:
    # https://github.com/mihaigalos/dusage/commit/842b866fd6d56178c24dc8eb0d14282066d6be45
    inreplace "Cargo.lock", /(name = "dusage"\nversion = )"0\.4\.0"/, "\\1\"#{version}\"" if build.stable?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # `--version` only prints the program name, the version is part of the help header.
    assert_match "dusage #{version}", shell_output("#{bin}/dusage --help")

    output = shell_output("#{bin}/dusage --copy-friendly")
    assert_match(/^Filesystem\s+Size\s+Used\s+Avail\s+Use%/, output)
    assert_match(%r{^\S+\s+[\d.]+[KMGTPE]?\s.*%.*\s/$}, output)
    assert_match(/^Filesystem\s+INodes\s+IUsed\s+IFree/, shell_output("#{bin}/dusage --inodes"))
  end
end
