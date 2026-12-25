class Kl < Formula
  desc "Interactive Kubernetes log viewer for the terminal"
  homepage "https://github.com/robinovitch61/kl"
  url "https://github.com/robinovitch61/kl/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "774b77fce41798abb057e01996740850c52d27457b38499abe91af3ea65d3bc9"
  license "MIT"
  head "https://github.com/robinovitch61/kl.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/robinovitch61/kl/cmd.Version=#{version}")
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/kl --version")
    assert_match "error compiling log regex", shell_output("#{bin}/kl --log-regex '['", 1)

    (testpath/"kubeconfig").write <<~YAML
      apiVersion: v1
      kind: Config
      current-context: missing-context
    YAML
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/kl --kubeconfig #{testpath}/kubeconfig") do |r, w, pid|
      Timeout.timeout(20) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("missing-context")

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
    assert_match "missing-context", output
    refute_match "panic:", output
  end
end
