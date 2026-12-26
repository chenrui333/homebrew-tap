class Redthread < Formula
  desc "Sticky-note pegboard TUI"
  homepage "https://github.com/B33pBeeps/redthread"
  url "https://github.com/B33pBeeps/redthread/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "9f252d295ba396df1679d916ab21e3128145c26151df040d67744f2d8e0be58b"
  license "MIT"
  head "https://github.com/B33pBeeps/redthread.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4e580b90195b43a89b69fdc73c9e12c8c91ba92707c70d158eb01f94379675ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a4b4b3a204b41f384e8b80ab485894d7145eeb75e4bba2c3ed097eda87112a74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a4b4b3a204b41f384e8b80ab485894d7145eeb75e4bba2c3ed097eda87112a74"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4d7cd4dfe52026e21f213b256d8753cd57dd01908dcf68bf85524295c9ddb90f"
    sha256 cellar: :any,                 x86_64_linux:  "a54dc78e48b73bfe65d4a93bf8a61eed664943b2868c9512e4fc1ad5137315f5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/redthread"
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    # The `screen` terminal type skips the background color query, which nothing would answer here.
    output = +""
    PTY.spawn({ "TERM" => "screen-256color", "XDG_DATA_HOME" => testpath.to_s }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/redthread --theme light") do |r, w, pid|
      Timeout.timeout(20) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("\e[?1049h")

          w.write "q"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
        # macOS cannot reap a child with unread PTY output, so close both ends first.
        r.close
        w.close
        Process.wait(pid)
      end
    end
    notes = JSON.parse((testpath/"redthread/notes.json").read)
    assert_equal "light", notes["theme"]
    refute_empty notes["boards"]
  end
end
