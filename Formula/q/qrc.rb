class Qrc < Formula
  desc "QR code generator for text terminals"
  homepage "https://github.com/fumiyas/qrc"
  url "https://github.com/fumiyas/qrc/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "1f1159e51ff4a5a5b7e1ce301e15330adf0a176c27450676b3fca17753cac914"
  license "MIT"
  head "https://github.com/fumiyas/qrc.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "32603f5bc3ec0d0b49289e7aefe6395536678245ff5fd98644ec78ef9d08f8bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e4aa5de057d2c2780ae766ba65c0db8bd9064f671fddb788a7e70b3d4df33781"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e4aa5de057d2c2780ae766ba65c0db8bd9064f671fddb788a7e70b3d4df33781"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f1cf8583cf0de83214e9f0b6f655ab77e6eb4bb688ae82f60f3517455b12e493"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b40fb8b6a0e21ce2ac822848840970df4fc41518558297ac48bfaa21fe3aac04"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/qrc"
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    expected = <<~EOS
      █▀▀▀▀▀▀▀██▀█▀▀█▀▀▀▀▀▀▀█
      █ █▀▀▀█ █▀ ▄ ▀█ █▀▀▀█ █
      █ █   █ ██▄▀▄▀█ █   █ █
      █ ▀▀▀▀▀ █▀█▀█ █ ▀▀▀▀▀ █
      █▀▀▀█▀▀▀▀  ▀ ▄▀▀███▀███
      █▄█▀▀██▀▀▄▀ ▄▀▀█▀▀▀▀  █
      ██▄▀▀▀▀▀█  ▀█▀██▄▀██▄██
      █▀▀▀▀▀▀▀█  ▀▄ ▀▄▄ █  ▀█
      █ █▀▀▀█ █ ▄█ ▀▀█ ███▀██
      █ █   █ █▀▀▀  ▄█▄ █ ▄▀█
      █ ▀▀▀▀▀ █ ▀▄ ███▀▄██ ▀█
      ███████████████████████
    EOS
    assert_equal expected, pipe_output("#{bin}/qrc --output-format unicode", "Hello, World!", 0)

    output = shell_output("#{bin}/qrc --scale 0 test 2>&1", 1)
    assert_match "invalid --scale: 0 (must be >= 1)", output
  end
end
