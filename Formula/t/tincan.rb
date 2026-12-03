class Tincan < Formula
  desc "Serverless peer-to-peer voice and text chat for your terminal"
  homepage "https://tincan.rs"
  url "https://github.com/bilalyazicioglu/tincan-cli/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "d36aad0f4a4c5c2126dd3ac76caf14706e5381a2138757ec17f2d059979d31f3"
  license "MIT"
  head "https://github.com/bilalyazicioglu/tincan-cli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e9549fb62c319c571e72ceddec4f731dafaf2dae3ac8e541f5ba0ac68cec77c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7e168bf08fde9d3acdf886c420ccc46e63dca7875750f0650675712e6cdb1e21"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a536664c58399842b4d29c067cc95f027e33b65fcdb278b87e52c7ed374dafa6"
    sha256 cellar: :any,                 arm64_linux:   "f7df7fad887341b847b3d28b3db21c0f0d3d921d492dfc3af2702e985c565b1b"
    sha256 cellar: :any,                 x86_64_linux:  "6ab60c3f3457a507034517cb85808e37ad879459e1c8d558672693cd67a91676"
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
