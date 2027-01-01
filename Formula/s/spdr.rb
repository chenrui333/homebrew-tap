class Spdr < Formula
  desc "Read-only DDR5 SPD decoder and semantic linter in Rust"
  homepage "https://github.com/Pactolus-Microelectronics/spdr"
  url "https://static.crates.io/crates/spdr-cli/spdr-cli-0.1.3.crate"
  sha256 "b7878ba774fa26272e19505b095a64b60d6965adcd771ed49bfb005651885168"
  license "Apache-2.0"
  head "https://github.com/Pactolus-Microelectronics/spdr.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6b36f020d236d4f488d21691344efafed9476488fd9041d740651fb81eb97c4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8548a22bb3560baddaa0a0fa919a7b59911347de49e331ac8d82441f16dbbacb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4dd7735528357dee358ce530bca0a5db482b2e2b01a8b0c10159b5a20b1383d7"
    sha256 cellar: :any,                 arm64_linux:   "0556c654f0fefa91103ef1a8751ff0c82a10989337192a5dc039d91d629831e1"
    sha256 cellar: :any,                 x86_64_linux:  "672fbeb4667ac7d2a6ae0f2af586d1c62d4a1bdd51ad47929ce16687e56a4018"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    args = build.head? ? std_cargo_args(path: "spdr-cli") : std_cargo_args
    system "cargo", "install", *args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/spdr --version")
    output = shell_output("#{bin}/spdr not-a-real-command 2>&1", 2)
    assert_match "unrecognized subcommand", output
  end
end
