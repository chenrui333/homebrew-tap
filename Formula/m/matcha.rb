class Matcha < Formula
  desc "Terminal email client built with Bubble Tea"
  homepage "https://matcha.email/"
  url "https://github.com/floatpane/matcha/archive/refs/tags/v1.9.1.tar.gz"
  sha256 "86fc69dadf5f9c1f08523832d3fa8fa92dc1f1dc544eb7d3151ac0c2976c5cd5"
  license "MIT"
  head "https://github.com/floatpane/matcha.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1c31dc60cc979f7c0f0ee8783e85cfe4a3d464e44c0b2cad0704ae82a50e247c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ad6771932d76587d8b4fef61917fb6baf3348621674280fb57a5639ecb8d78dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f7dd365d646f37737664d371d74e9ef13aa74fd1788bc73bf095504340fdf12c"
    sha256 cellar: :any,                 arm64_linux:   "28a61647c0856bd028c3e5cc42519d92aa369fdd6c00e05d9a5c54e5e8eddb24"
    sha256 cellar: :any,                 x86_64_linux:  "568705e2f64faa2c39bdc100bba8ac5c1d0dcdd0c6e373e5aa02dc314f6955e7"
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
