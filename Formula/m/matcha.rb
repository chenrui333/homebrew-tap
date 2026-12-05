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
    manifest_sha256 "11fe5b195dc56dbf39d3f1300f1c01c4fa2ced70abe4eb0179d49ce2c05484ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a686eed76eab2af0dd350228ee30c52c33a92296ac808580c9f96eca8190e748"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ea70af21bb368eb909839d0cbe51660074d703735286eab593d948e4518caa91"
    sha256 cellar: :any,                 arm64_linux:   "b7d0736c42601eded05d692081c9c935aef898057ec50b7b4cde58b371815323"
    sha256 cellar: :any,                 x86_64_linux:  "291e9bfb9e2c44808536323f8f6e215229a7d25711fee038d7403be0eb04deac"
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
