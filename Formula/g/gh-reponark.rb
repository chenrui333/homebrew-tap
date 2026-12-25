class GhReponark < Formula
  desc "Explore and audit settings across your GitHub repositories"
  homepage "https://github.com/admcpr/gh-reponark"
  url "https://github.com/admcpr/gh-reponark/archive/refs/tags/v1.0.8.tar.gz"
  sha256 "3b200d6b388111959763dbe788d8d2deb5a0e742f9d2a8546f8838badd62a729"
  license "MIT"
  head "https://github.com/admcpr/gh-reponark.git", branch: "main"

  depends_on "go" => :build
  depends_on "gh"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}")
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/gh-reponark --version")
    assert_match 'unknown flag "--invalid"', shell_output("#{bin}/gh-reponark --invalid 2>&1", 2)

    # The demo mode lists built-in sample accounts without contacting GitHub.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/gh-reponark --demo") do |r, w, pid|
      Timeout.timeout(20) do
        loop do
          output << r.readpartial(4096)
          next unless output.match?(/nightshade/i)

          w.write "\x03"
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
    assert_match(/nightshade/i, output)
  end
end
