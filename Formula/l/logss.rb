class Logss < Formula
  desc "TUI for splitting and visualizing log streams"
  homepage "https://github.com/todoesverso/logss"
  url "https://github.com/todoesverso/logss/archive/refs/tags/v0.0.4.tar.gz"
  sha256 "5dce126a29dff6646c585e5d0a4fe89423e9a789f4685102136e1e647786072a"
  license "MIT"
  head "https://github.com/todoesverso/logss.git", branch: "main"

  # Older `v1.x` prerelease tags sort above the current `v0.x` releases.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "111821d1213f69d3248c1e0171cf4a9b4ec434b214b202554bb613c2b6d853b3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c88b677d4f9d13178773303b72124dc60ca0f8e1c3a4691bdcea2ebbf8abae70"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "736019bcdbade65c2dc210172d630af9e7e8670393fa619f337d58114123cea7"
    sha256 cellar: :any,                 arm64_linux:   "1d60a3d007969c6bdc31542375a8f210a167f478ff76b6f4df1be02b300acb37"
    sha256 cellar: :any,                 x86_64_linux:  "86b9a6307ddf15e1051cb682c666dc71c58e87cadd661a335e56ae71bb90e998"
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

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output = shell_output("#{bin}/logss -c '*' 2>&1", 1)
    assert_match "Failed to parse regexp", output

    (testpath/"app.log").write "INFO ready\nERROR timeout on db\nINFO done\n"
    matches = testpath/"matches/timeout.txt"
    matches.dirname.mkpath
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/logss -c timeout -C 'cat app.log' -o matches") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until matches.exist? && !matches.empty?
        w.write "\u0003"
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
      # macOS cannot reap a killed child while its PTY output is unread.
      r.close
      w.close
      Process.wait(pid)
    end

    assert_equal "ERROR timeout on db\n", matches.read
  end
end
