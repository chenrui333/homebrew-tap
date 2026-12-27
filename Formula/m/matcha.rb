class Matcha < Formula
  desc "Terminal email client built with Bubble Tea"
  homepage "https://matcha.email/"
  url "https://github.com/floatpane/matcha/archive/refs/tags/v1.9.0.tar.gz"
  sha256 "ff5c55f6b443528f5174d91a6f832aabae38925bb5523dee1bcddb5b3c81711f"
  license "MIT"
  revision 1
  head "https://github.com/floatpane/matcha.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d1bc5bec4070cce1aa0cdfb32c3d646fbc2944e51870706fe867d7d224bef1f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fecb8da907c9047f7bab04ca32bae812e13584ae6ba7494f0dc07aedbcd492b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fc4b9f2a654b4c5d0f74f981cb92a02ce94dac5b37a9654efe1008c961f9210d"
    sha256 cellar: :any,                 arm64_linux:   "2c4f0ad4a23332609e63db9cac3496e332a778af7c1e214fbf25d93211601293"
    sha256 cellar: :any,                 x86_64_linux:  "4c32ff2bdbfdac0a4834ab45e27670264cbb10dfc8fe31b2d3d33c7616fced88"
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
    # Linux resolves the executable to the path of the installed version, which disappears on upgrade.
    # The desktop entries for `mailto:` and `matcha:` links record it.
    inreplace "cli/integration.go", "os.Executable()", "\"#{opt_bin}/matcha\", error(nil)" if OS.linux?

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

    if OS.linux?
      (testpath/"bin/xdg-mime").write "#!/bin/sh\n"
      chmod 0755, testpath/"bin/xdg-mime"
      ENV.prepend_path "PATH", testpath/"bin"
      assert_match "Successfully registered", shell_output("#{bin}/matcha setup-mailto")
      assert_match "Exec=#{opt_bin}/matcha %u", (testpath/".local/share/applications/matcha.desktop").read
    end
  end
end
