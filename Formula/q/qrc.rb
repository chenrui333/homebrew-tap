class Qrc < Formula
  desc "QR code generator for text terminals"
  homepage "https://github.com/fumiyas/qrc"
  url "https://github.com/fumiyas/qrc/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "1f1159e51ff4a5a5b7e1ce301e15330adf0a176c27450676b3fca17753cac914"
  license "MIT"
  head "https://github.com/fumiyas/qrc.git", branch: "master"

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
