class Termide < Formula
  desc "Cross-platform terminal-based IDE, file manager, and virtual terminal"
  homepage "https://termide.github.io"
  url "https://github.com/termide/termide.git",
      tag:      "0.53.0",
      revision: "eba9b911b887d7b8c06670cc8b1b6d722268d060"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ba5b2979aa47f280fab2686d21bca835598296eac79a6847a2ed10cd788a71f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f358caec0816c979fc79c3e14a1d86fd21f4374492d64a3957cfdb51fd240493"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c50c60bf6ded66cd45f181f56f1003e762c734b76daaf2b90379ea81685dc201"
    sha256 cellar: :any,                 arm64_linux:   "1fc94dc8a56f51a7ae95116f7a26a150573e8f2ca783cd04c31b29906b2647d8"
    sha256 cellar: :any,                 x86_64_linux:  "5b854259391d017f2c0b0d204866827f916c074ade8f62018b6556173b428bc5"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/termide --version")

    output = shell_output("#{bin}/termide --config #{testpath}/missing.toml --diagnostics 2>&1", 1)
    assert_match "load: config file not found", output
    assert_match "One or more checks failed", output
  end
end
