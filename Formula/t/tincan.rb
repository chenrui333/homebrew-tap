class Tincan < Formula
  desc "Serverless peer-to-peer voice and text chat for your terminal"
  homepage "https://tincan.rs"
  url "https://github.com/bilalyazicioglu/tincan-cli/archive/refs/tags/v0.4.3.tar.gz"
  sha256 "a8a2bb0aaf120d8e579c9d6ea654dd2a065fdd77b92f63fe7d3351d763b6b712"
  license "MIT"
  head "https://github.com/bilalyazicioglu/tincan-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fb830781ea3ab102b49a7dfb39061ff2c45754109d39670ba00c85fc978f051f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c1096191f96224d79eb4109975b56523ad1ea19cf988e2416cbd96bb25509b95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1a1aa8a1981670a1936501361bb4e093cfde35736818e861313a91056c8252ae"
    sha256 cellar: :any,                 arm64_linux:   "534d6bd1f4c25f089774b90807481eb817726f1e8545f8b7259450bd64723f20"
    sha256 cellar: :any,                 x86_64_linux:  "39a676acc580cd725205d263520ef07171d9f6a576d42d1b4fbc3814683daeec"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "opus"

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # audiopus_sys defaults to static Opus on macOS; select its shared-library feature.
    inreplace "Cargo.toml", 'audiopus = "0.2.0"', <<~TOML.chomp
      audiopus = "0.2.0"
      audiopus_sys = { version = "0.1.8", features = ["dynamic"] }
    TOML
    inreplace "Cargo.lock", ' "audiopus",', " \"audiopus\",\n \"audiopus_sys\","

    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"tincan", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tincan --version")

    # The malformed invite is rejected before creating an endpoint or initializing audio.
    invite = (["1111"] * 13).join("-")
    output = shell_output("#{bin}/tincan join #{invite} --no-voice 2>&1", 1)
    assert_match "the invite code contains an invalid character", output
  end
end
