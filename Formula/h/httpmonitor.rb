class Httpmonitor < Formula
  desc "Terminal interface for monitoring HTTP targets"
  homepage "https://github.com/ricoberger/httpmonitor"
  url "https://github.com/ricoberger/httpmonitor/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "151d77376fee6200e07cf24493eac1d5cdf4f825c4b12a20fb11bdd4a3e3a8b1"
  license "MIT"
  head "https://github.com/ricoberger/httpmonitor.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "27c4e54034f9d4fbe61f44334d6f46aabfbcdea84c5206ce5c37fb54429a8689"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "232e1d6ea41c241e5d77d3ef1373b0a7754249c9aa12871cb789e86422c97fd3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "232e1d6ea41c241e5d77d3ef1373b0a7754249c9aa12871cb789e86422c97fd3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5d96f768e21a90709bb7626ca9e3ea2f3519b138a7af650730d4253a2831a457"
    sha256 cellar: :any,                 x86_64_linux:  "c425d35d897ef3c36d676255f8729188357303d473eb8d2ca0c246435ddc8af9"
  end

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
