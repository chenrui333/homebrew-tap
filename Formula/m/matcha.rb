class Matcha < Formula
  desc "Terminal email client built with Bubble Tea"
  homepage "https://matcha.email/"
  url "https://github.com/floatpane/matcha/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "82b00cc6e99a3f9ad6721f553db9752fea4ae56a57ba2da78c2480e79c2369e0"
  license "MIT"
  head "https://github.com/floatpane/matcha.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "57ffeb1200f29b4d025b58e055b6044d96d0f582c07d7458bb59d89285d90ae2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "25d7c1bcc6398efebf37b5208ff082a5ad9fdd3623d760d1d659ff103feaa74e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "806f30edcc4da9850cb8acb24492beabd31f5f5c8ac903c1ff5e8811fb6443b1"
    sha256 cellar: :any,                 arm64_linux:   "e1b40f51a9fb0e100fe081110b8abe7b80a1a5274340d2e66538f19dc7018e06"
    sha256 cellar: :any,                 x86_64_linux:  "1787ee34059c6324bf35e7f7413b29ea7d0be23fc5eca1719b36410a283486f5"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "pcsc-lite"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "go", "build", *std_go_args
  end

  test do
    output_file = testpath/"matcha-test.log"
    pid = fork do
      Process.setsid
      $stdin.reopen(File::NULL)
      $stdout.reopen(output_file, "w")
      $stderr.reopen(output_file, "a")
      exec bin/"matcha"
    end
    Process.wait(pid)

    output = output_file.read
    assert_match "Alas, there's been an error", output
    assert_match "/dev/tty", output
  end
end
