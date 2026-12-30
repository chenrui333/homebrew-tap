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
    manifest_sha256 "b41db2409b52e334a1c4c48ac1ebb9b441973c2a385e312f2d1b32b948ede974"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a7e67102a0bf6bf796f01feb4bb6a7df7ee636d9470d17a0810d3401b67d8fa1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "571126002b002c988b801c39fd7e04d10eed65f0125a6c4c4f8fb97483f96d17"
    sha256 cellar: :any,                 arm64_linux:   "515c0a9b24efae62139cea927b18ef3cde4dfdf74172acd99e99c83306ffcc84"
    sha256 cellar: :any,                 x86_64_linux:  "b528dc9cdd874f7c682a9f09a92fb2dc585aec4db566c9ec5e5f8c3512e14173"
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
