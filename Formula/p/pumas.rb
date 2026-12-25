class Pumas < Formula
  desc "Power usage monitor for Apple Silicon"
  homepage "https://github.com/graelo/pumas"
  url "https://github.com/graelo/pumas/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "5ea126ac5a466e4bad6036f857c6269444996b0fc7763c8f56af08bb38fbf9fa"
  license "MIT"
  head "https://github.com/graelo/pumas.git", branch: "main"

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
