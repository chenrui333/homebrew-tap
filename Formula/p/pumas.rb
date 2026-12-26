class Pumas < Formula
  desc "Power usage monitor for Apple Silicon"
  homepage "https://github.com/graelo/pumas"
  url "https://github.com/graelo/pumas/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "5ea126ac5a466e4bad6036f857c6269444996b0fc7763c8f56af08bb38fbf9fa"
  license "MIT"
  head "https://github.com/graelo/pumas.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a9fb29a4ccaf8994485b6e4ce28b766dd7a5494b451be5210da494f7e1dc9c81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5c4199e7b664ede954fd8467b2e4aa7264d59884e09b01116c7a6b8f211e3eb3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c3603cebc7806059940837086a9d6c1eee0b09709c49bfe95b7a79c99ca8a0ae"
  end

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Upstream denies Cargo warnings, which newer toolchains can add.
    rm ".cargo/config.toml"

    system "cargo", "install", *std_cargo_args
    man1.install "man/pumas.1"
    generate_completions_from_executable(bin/"pumas", "generate-completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pumas --version")

    # FIXME: Sampling needs root and a physical GPU; assert on a sample when a replay mode is available.
    output = shell_output("#{bin}/pumas run --metrics cpu,homebrew 2>&1", 2)
    assert_match "unknown metric group 'homebrew'", output
    refute_match "panicked", output
  end
end
