class Dusage < Formula
  desc "Command-line disk usage viewer for space and inodes"
  homepage "https://github.com/mihaigalos/dusage"
  url "https://github.com/mihaigalos/dusage/archive/refs/tags/0.4.1.tar.gz"
  sha256 "6cad5ae5025ce0806b85cde35cc93b910e1aa6221db7e932603ca2791b572a77"
  license "MIT"
  head "https://github.com/mihaigalos/dusage.git", branch: "main"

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
