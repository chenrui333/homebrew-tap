class Httpmonitor < Formula
  desc "Terminal interface for monitoring HTTP targets"
  homepage "https://github.com/ricoberger/httpmonitor"
  url "https://github.com/ricoberger/httpmonitor/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "151d77376fee6200e07cf24493eac1d5cdf4f825c4b12a20fb11bdd4a3e3a8b1"
  license "MIT"
  head "https://github.com/ricoberger/httpmonitor.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"invalid.yaml").write <<~YAML
      targets:
        - name: missing-url
    YAML
    output = shell_output("#{bin}/httpmonitor -config invalid.yaml 2>&1", 1)
    assert_match "name and url are required for all targets", output

    (testpath/"targets.yaml").write <<~YAML
      targets:
        - name: first-target
          url: http://127.0.0.1:1
        - name: second-target
          url: http://127.0.0.1:2
    YAML
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 200 rows 40; exec #{bin}/httpmonitor -config targets.yaml") do |reader, writer, pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("second-target")
        writer.write "q"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      Process.kill("TERM", pid)
      reader.close
      writer.close
      Process.wait(pid)
    end
    assert_match "first-target", output
    assert_match "TCP Connection", output
  end
end
