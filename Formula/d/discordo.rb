class Discordo < Formula
  desc "Lightweight, secure, and feature-rich Discord terminal client"
  homepage "https://github.com/ayn2op/discordo"
  url "https://github.com/ayn2op/discordo/archive/77f21369b4d258eaec590d8f1353b6812683829e.tar.gz"
  version "unstable-2026-04-13"
  sha256 "69751db8d3bec788ad76c8da01675315fad8201d3601fbb39349c1c3b4f266b3"
  license "GPL-3.0-only"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1165bd7c6ab8525e704da7a8e4183a10cbc1133c177c3b5b7bcad4d8a029578c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4de781dc2d30fc87d8ee6cda876e494c92fa00d8b31073e6ed3fdd096afa44f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "635052ca791dd121994119ae39e5258d2e8aff746f4c560416d034e1773515af"
    sha256 cellar: :any,                 arm64_linux:   "1fd5e73684bb8d728221a4d1b5c42420ddfa95ae6216bc16c144d49729cb4648"
    sha256 cellar: :any,                 x86_64_linux:  "e78c903a048a70fb819e9662e8f526fbd3003a9127e881e3d2f00e2f16288480"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "libx11"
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
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"discordo", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output

    return unless OS.linux?

    require "pty"
    require "timeout"

    # Without a display, a working clipboard backend reports that X11 is missing.
    ENV.delete "DISPLAY"
    ENV.delete "WAYLAND_DISPLAY"
    log = testpath/"discordo.log"
    PTY.spawn({ "TERM" => "xterm-256color", "DISCORDO_TOKEN" => "test" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/discordo --config-path c.toml --log-path #{log}") do |r, _w, pid|
      reader = Thread.new do
        loop { r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      end
      Timeout.timeout(30) do
        sleep 0.1 until log.exist? && log.read.include?("failed to init clipboard")
      end
    ensure
      Process.kill "KILL", pid
      Process.wait pid
      reader&.join
    end
    assert_match "Failed to initialize the X11 display", log.read
  end
end
