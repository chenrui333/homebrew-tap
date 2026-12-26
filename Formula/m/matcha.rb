class Matcha < Formula
  desc "Terminal email client built with Bubble Tea"
  homepage "https://matcha.email/"
  url "https://github.com/floatpane/matcha/archive/refs/tags/v1.9.0.tar.gz"
  sha256 "ff5c55f6b443528f5174d91a6f832aabae38925bb5523dee1bcddb5b3c81711f"
  license "MIT"
  head "https://github.com/floatpane/matcha.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4f4c1a8edeed802b4b325fb63ec06184dff03a8e68287de81fb9453c930bf6d6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "96de4e2bd1ac910b8ffa82a78664a49819464387fc3f7e52acf43da42cbf4133"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "81691031a191a026a7b921fc7d94cd876e85163e1f9cbec46ec1a0124b33cda5"
    sha256 cellar: :any,                 arm64_linux:   "4dcb8bd8dcc5405a7b37561d8f2d63463fa761d6b1653256f863275f34dcd5ce"
    sha256 cellar: :any,                 x86_64_linux:  "acddc2a059ed18343d79a32ae132fc1e76b5da37f92f1eaab609e0fcfeab0e03"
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
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/matcha --version")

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
