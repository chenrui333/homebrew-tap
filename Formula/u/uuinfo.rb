class Uuinfo < Formula
  desc "Debug unique identifiers such as UUID, ULID and Snowflake"
  homepage "https://github.com/Racum/uuinfo"
  url "https://github.com/Racum/uuinfo/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "e00c008e6fc98d4b5aa829a6b7338358f7a577fbfadae78653be4c1772054206"
  license "BSD-3-Clause"
  head "https://github.com/Racum/uuinfo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2ca53598897fc6e0c8b4e39ab8f5c4af94a0db7861efd584c1f6f718965af5b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "87f662340a989d54e6d3a6a518aee1b7880e420872aecc3d342add25ee8f3aa5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6402911715950d3f4c6543ed9c455a5734545aa84b62ff3d47089cce8ed45c80"
    sha256 cellar: :any,                 arm64_linux:   "21e4ca02fe5e3037d46b2466d89c662eaf2b1a66dcd7a48b86d9a454ea4ba1db"
    sha256 cellar: :any,                 x86_64_linux:  "0506a4973ec05b60416557f39cd8b5d333f30b5cf0c7d3f6cc32862ee7fe1575"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/uuinfo --version")

    id = "017f22e2-79b0-7cc3-98c4-dc0c0c07398f"
    info = JSON.parse(shell_output("#{bin}/uuinfo --output json --force uuid #{id}"))
    assert_equal "7 (sortable timestamp and random)", info.fetch("version")
    assert_equal "2022-02-22T19:22:22.000Z", info.fetch("datetime")

    output = shell_output("#{bin}/uuinfo --force ulid homebrew", 1)
    assert_match "Invalid ID for this format.", output
  end
end
