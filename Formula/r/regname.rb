class Regname < Formula
  desc "Mass file renamer TUI using regular expressions"
  homepage "https://github.com/linkdd/regname"
  url "https://github.com/linkdd/regname/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "4ba8a0ea79ff314880368d17bc9837ef04918f2d6352d4350d70e07583654243"
  license "MIT"
  head "https://github.com/linkdd/regname.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "283eb46fc3f24621ee7428e14a8021459fc2ced1dc2cc1eb94983d9c46df5395"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5c893f8b87146779811ccc3da85246dce278e097c2d9f2076c8b242347d95cf3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3645e61444a43ba1539f8eeec54a51c8c037fa09d5785b5e4daef8be18b44f1d"
    sha256 cellar: :any,                 arm64_linux:   "ca15c9c7292b5eb722e41ef5276ad5cf586ed6a9707488cbf6e6eb6f18b8e908"
    sha256 cellar: :any,                 x86_64_linux:  "12c590ec7f637dacf730768becb1a5fcbea08cb088b8f76a5a375e2157b99f4d"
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
    assert_match "ERROR: No such file or directory", shell_output("#{bin}/regname missing 2>&1", 1)

    (testpath/"files").mkpath
    (testpath/"files/draft.txt").write "brew"
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/regname files") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("Rename:")
        # Focus the rename field, append a suffix and apply it.
        w.write "\t.bak\r"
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

    refute_path_exists testpath/"files/draft.txt"
    assert_equal "brew", (testpath/"files/draft.txt.bak").read
  end
end
