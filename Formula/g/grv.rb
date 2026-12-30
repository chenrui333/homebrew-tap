class Grv < Formula
  desc "Terminal interface for viewing Git repositories"
  homepage "https://github.com/r4d1um/grv"
  url "https://github.com/r4d1um/grv/archive/refs/tags/v0.3.4.tar.gz"
  sha256 "466ca59ffa35541d1476bc3f127441d820b34ce0c44d699a87dcdc4cf1b94459"
  license "GPL-3.0-only"
  revision 1
  head "https://github.com/r4d1um/grv.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ffcd3a04ef98d1866c18f9929d5c6325cbfe49012557d8efd8044b5d35d793d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1ecc391243ff6efdbad8a4a878ef4f6035eb03803e19bcc9d2aa20a55abec68f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d2fb7ce024bf16960ef95ac63ba0b4018a33d60e53711afa25ee5110808f8fe9"
    sha256 cellar: :any,                 arm64_linux:   "06f90732a224387725af21b90e7a8bfbdf11a6a2c0b597ac1b951fa380844ccc"
    sha256 cellar: :any,                 x86_64_linux:  "ea133ccf41b2c96cb76ec29a05cfecbaac1e2a1c0bb3186f748056e5e14c14e0"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "libgit2@1.9"
  depends_on "ncurses"
  depends_on "readline"

  deny_network_access!

  def fetch
    # Upstream builds against its own copy of libgit2 0.27.7, which no longer gets security fixes.
    # Use Homebrew's libgit2 through a git2go fork that supports 1.9; git2go itself stops at 1.5.
    # Upstream has no go.mod, so list the dependencies here.
    # TODO: Remove when upstream supports a maintained libgit2.
    cd "cmd/grv" do
      rm_r "vendor"
      {
        "gopkg.in/libgit2/git2go.v27" => "github.com/northhalf/git2go/v38",
        "github.com/Sirupsen/logrus"  => "github.com/sirupsen/logrus",
      }.each do |before, after|
        inreplace Dir["*.go"].select { |file| File.read(file).include?(before) }, before, after
      end
      Pathname("go.mod").write <<~EOS
        module github.com/rgburke/grv/cmd/grv

        go 1.25.0

        require (
          github.com/bradfitz/slice v0.0.0-20180809154707-2b758aa73013
          github.com/gobwas/glob v0.2.3
          github.com/mattn/go-runewidth v0.0.14
          github.com/northhalf/git2go/v38 v38.0.0
          github.com/rgburke/goncurses v0.0.0-20180201210814-74f667ab258b
          github.com/rjeczalik/notify v0.9.3
          github.com/sirupsen/logrus v1.9.4
          github.com/stretchr/testify v1.8.1
          github.com/tchap/go-patricia v2.3.0+incompatible
          go4.org v0.0.0-20201209231011-d4a079459e60
        )
      EOS
      system "go", "mod", "tidy"
      system "go", "mod", "download"
    end
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = "-s -w -X 'main.version=#{version}' -X 'main.buildDateTime=#{time.iso8601}'"
    cd "cmd/grv" do
      system "go", "build", *std_go_args(ldflags:)
    end
  end

  test do
    require "pty"
    require "timeout"

    assert_match "GRV - Git Repository Viewer #{version}", shell_output("#{bin}/grv -version")

    system "git", "init", "--initial-branch=main", "repo"
    cd "repo" do
      system "git", "config", "user.name", "BrewTest"
      system "git", "config", "user.email", "brew@test.invalid"
      system "git", "commit", "--allow-empty", "-m", "cellarkeg"
    end

    # The commit subject only appears after libgit2 has read the repository.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 200 rows 50; exec #{bin}/grv -repoFilePath repo") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("cellarkeg")
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # Unread output blocks reaping on macOS until both ends are closed.
      r.close
      w.close
      Process.wait(pid)
    end
    assert_match "cellarkeg", output
  end
end
