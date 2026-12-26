class Httplab < Formula
  desc "Inspect HTTP requests and mock responses from the terminal"
  homepage "https://github.com/qustavo/httplab"
  url "https://github.com/qustavo/httplab/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "128a08a9adc608bbace2f3c0725355356931771d09ee0855e4ee1937e1744ec4"
  license "MIT"
  head "https://github.com/qustavo/httplab.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "250d34096c2cf92fb6b401a64a5c6a137ba2e00993c5c8ef7a2bda74c5b9e318"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5ed4fe35e1be875bcc46104844600af74a046fc43cea8653aae3eb7d51e857ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5ed4fe35e1be875bcc46104844600af74a046fc43cea8653aae3eb7d51e857ee"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9c3b73bc191ce335177273ac0035b5c357c00c07186a38c28d40c1a9f66baa6d"
    sha256 cellar: :any,                 x86_64_linux:  "04d635a18e1239b2234b969d741e560975a87278fb1e14975a94ae67bf39f2cc"
  end

  depends_on "go" => :build

  # The test sends a request to the loopback server that httplab runs.
  allow_network_access! :test

  def fetch
    # Upstream uses termbox-go 1.1.1, but this formula has only been built and tested with 1.1.2.
    # TODO: Remove once a build without this update passes on a runner.
    system "go", "get", "github.com/nsf/termbox-go@v1.1.2"
    system "go", "mod", "download"
  end

  def install
    # The release was tagged with a development version string.
    if build.stable?
      inreplace "cmd/httplab/main.go", 'const VERSION = "v0.5.0-dev"', "const VERSION = \"v#{version}\""
    end

    system "go", "build", *std_go_args, "./cmd/httplab"
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/httplab --version")

    port = free_port
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/httplab --port #{port} --body brewed") do |r, w, pid|
      Timeout.timeout(60) do
        url = "http://127.0.0.1:#{port}/homebrew-test"
        response = shell_output("curl --silent --include --retry 5 --retry-connrefused #{url}")
        assert_match "HTTPLab", response
        assert_match "brewed", response

        output << r.readpartial(4096) until output.include?("/homebrew-test")
        w.write "\x03"
        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      end
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      r.close
      w.close
      Process.wait(pid)
    end
    assert_match "/homebrew-test", output
    refute_match "panic", output
  end
end
