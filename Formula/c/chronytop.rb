class Chronytop < Formula
  desc "Terminal dashboard for monitoring chrony NTP servers"
  homepage "https://github.com/geerlingguy/chronytop"
  url "https://github.com/geerlingguy/chronytop/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "4fd27cf6b6437f29a65ed645390d206930aa591642e8e27b89b755a9f98cba1a"
  license "MIT"
  head "https://github.com/geerlingguy/chronytop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ce3444bbe9d0c82f0fc493bab06e4f8af24b0603e38079cbd6e6a575d84b3caf"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "ded0503b0c0ac907497e5629a2e9acf9020ca2828be4e8a859ebd98084b5ef46"
    sha256 cellar: :any,                 x86_64_linux: "3fa6fa0b84c7250332a2859bf5eb1b6bfa18aefd8d8b431566b5159e377b5984"
  end

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/chronytop -version")
    assert_match "-host and -socket cannot be used together",
                 shell_output("#{bin}/chronytop -host localhost -socket /tmp/chronyd.sock 2>&1", 2)

    # Doubling the sample interval with `+` makes chronytop save its settings on exit.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color", "XDG_CONFIG_HOME" => testpath.to_s }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/chronytop -socket #{testpath}/chronyd.sock") do |r, w, pid|
      Timeout.timeout(20) do
        loop do
          output << r.readpartial(4096)
          next unless output.include?("\e[?1049h")

          w.write "+q"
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
    assert_match "interval = 2s", (testpath/"chronytop/chronytop.conf").read
  end
end
