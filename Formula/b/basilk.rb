class Basilk < Formula
  desc "TUI for managing tasks with minimal kanban logic"
  homepage "https://github.com/GabAlpha/basilk"
  url "https://github.com/GabAlpha/basilk/archive/refs/tags/0.2.1.tar.gz"
  sha256 "d82fd61004c806359d79b0acd4e38943e505d27e666cec1cc6bbe82de08c0ccd"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/GabAlpha/basilk.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "33e01b5138994466b80f38d95c5be4a6e128fb88e3c13cbd4eb72c5ec792adaf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "849a325f359bfd7d7cbbd49f3276abd45d6cb194c6f80feddcf72d47a7d74ea3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4543347f9bdff3a10a31d77bccdb79f592302a2f5a73a783cd5a8fa254d85b27"
    sha256 cellar: :any,                 arm64_linux:   "e5e78b2c987bb43e2f9759c9c4f484438c28c11ac9c5a31dc65176025f4e2617"
    sha256 cellar: :any,                 x86_64_linux:  "1647d217ba0478594d8b0282f86a94d2dd03f13d9019427ad654a075e82894cb"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/basilk --version")

    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/basilk") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("\e[?1049h")
        # Add a project, then quit.
        w.write "nhomebrew\rq"
        loop { output << r.readpartial(4096) }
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

    config_dir = testpath/(OS.mac? ? "Library/Application Support/basilk" : ".config/basilk")
    projects = JSON.parse(config_dir.glob("*.json").first.read)
    assert_equal [{ "title" => "homebrew", "tasks" => [] }], projects
  end
end
