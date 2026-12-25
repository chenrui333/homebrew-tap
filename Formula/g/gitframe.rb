class Gitframe < Formula
  desc "Terminal workspace for reviewing Git changes and history"
  homepage "https://github.com/hiroaqii/gitframe"
  url "https://github.com/hiroaqii/gitframe/archive/refs/tags/v0.1.17.tar.gz"
  sha256 "9b8364eedbb0a20b904dfb6bec18104d55601e0ee5a635d068d9a499fb52c346"
  license "MIT"
  head "https://github.com/hiroaqii/gitframe.git", branch: "main"

  depends_on "zig" => :build

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch=all"
  end

  def install
    system "zig", "build", *std_zig_args
  end

  def caveats
    <<~EOS
      GitFrame requires Git 2.45.1 or newer on PATH.
      If your system Git is older, install a current version with `brew install git`.
    EOS
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/gitframe --version")

    git_version = shell_output("git --version")[/\d+\.\d+\.\d+/]
    if Version.new(git_version) < Version.new("2.45.1")
      output = shell_output("#{bin}/gitframe --no-transition changes.patch 2>&1", 1)
      assert_match "Git 2.45.1 or later is required.", output
      assert_match "Detected Git version: #{git_version}", output
      next
    end

    (testpath/"changes.patch").write <<~PATCH
      diff --git a/drinks.txt b/drinks.txt
      --- a/drinks.txt
      +++ b/drinks.txt
      @@ -1,2 +1,2 @@
       ale
      -cider
      +perry
    PATCH
    output = +""
    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
                          "stty rows 40 cols 120; exec #{bin}/gitframe --no-transition changes.patch")
    begin
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("drinks.txt") && output.include?("perry")
      end
    rescue EOFError, Errno::EIO, Timeout::Error
      nil
    ensure
      Process.kill "KILL", pid
      r.close
      w.close
      Process.wait pid
    end
    assert_match "drinks.txt", output
    assert_match "perry", output
  end
end
