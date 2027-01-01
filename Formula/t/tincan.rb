class Tincan < Formula
  desc "Serverless peer-to-peer voice and text chat for your terminal"
  homepage "https://tincan.rs"
  url "https://github.com/bilalyazicioglu/tincan-cli/archive/refs/tags/v0.4.4.tar.gz"
  sha256 "d771333c209ef20a302ef61e5e85a2a303849da705ab2092cde9905d2d88c464"
  license "MIT"
  head "https://github.com/bilalyazicioglu/tincan-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "38d6dcf5372f7ceeea592a2140e1eaccc74763befa36d876298c25eda77f0b85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4d207eac61295951f59024ea4d0199a58d7e55a94a431c64c574dbc0abc0c545"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "24e207e9c0f1cd6694466e2f0ecc2f542cfed67906c2b0de14f2131f8272ba49"
    sha256 cellar: :any,                 arm64_linux:   "aacc6050e18a9832d8ff8383a6ccf0248ee5eb399fe12918c8f8914a6973ce9f"
    sha256 cellar: :any,                 x86_64_linux:  "b31678a2f3968ed1c687a69d1abc08b321485292d3206936e06248a149acfc86"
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
