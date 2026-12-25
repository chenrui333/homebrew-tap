class Planor < Formula
  desc "TUI for AWS, Vultr, Heroku and Render cloud services"
  homepage "https://github.com/mrusme/planor"
  url "https://github.com/mrusme/planor/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "504a4d5e3f5562e5950ccc8bec334f774778c0642298945082157f1a623f0a8c"
  license "GPL-3.0-only"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  def caveats
    <<~EOS
      The upstream project is archived, so planor will not receive further updates.
    EOS
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"aws/config").write <<~INI
      [profile homebrew]
      region = us-east-1
    INI
    env = { "AWS_CONFIG_FILE" => "#{testpath}/aws/config", "TERM" => "screen-256color" }
    output = +""
    PTY.spawn(env, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/planor -c aws -p homebrew") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("CloudWatch Logs")
        # Switch to the second tab, then quit.
        w.write "\x0e"
        output << r.readpartial(4096) until output.include?("Pipelines")
        w.write "q"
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
    assert_match "Elastic Cloud Compute", output
    assert_match "CodePipeline", output
    refute_match "panic", output
  end
end
