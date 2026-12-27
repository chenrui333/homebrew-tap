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
    manifest_sha256 "ac8a9d35f44b32e12a35f13e28cf7e223a97de34adba427ac46f67d570c75200"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cf3b244e13897fed58992d90c102ce7474f285293e732b4cff13990028e342ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9ac08ee41a112bc695db5af2d4cb8131379920757c0ecdd5a7db36fb803f0731"
    sha256 cellar: :any,                 arm64_linux:   "6db45b4c489474c7e7953feb0e3d7d7b0919d8ac42de762bf9a34b1ad10903dd"
    sha256 cellar: :any,                 x86_64_linux:  "8abb2ebbef4a118f7b2c67f7f0685c9281e733e64809b602d5691c30b20fd440"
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
