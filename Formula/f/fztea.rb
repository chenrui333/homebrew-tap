class Fztea < Formula
  desc "Control a Flipper Zero from the terminal or over SSH"
  homepage "https://github.com/jon4hz/fztea"
  url "https://github.com/jon4hz/fztea/archive/refs/tags/v0.6.4.tar.gz"
  sha256 "62082f21bed8b068168481ed0ba3ab22eb99b210ee44d937c73bc68cfd75837d"
  license "MIT"
  head "https://github.com/jon4hz/fztea.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/jon4hz/fztea/internal/version.Version=#{version}
      -X github.com/jon4hz/fztea/internal/version.Commit=#{tap.user}
      -X github.com/jon4hz/fztea/internal/version.Date=#{time.iso8601}
      -X github.com/jon4hz/fztea/internal/version.BuiltBy=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"fztea", shell_parameter_format: :cobra)
    (man1/"fztea.1").write Utils.safe_popen_read(bin/"fztea", "man")
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/fztea version")

    # Act as a Flipper Zero on a pseudo terminal and refuse the RPC session.
    # `sleep` holds the terminal open, since the macOS sandbox does not allow `PTY.open`.
    log = testpath/"fztea.log"
    request = +""
    status = nil
    PTY.spawn("/bin/sh", "-c", "stty raw -echo; tty; exec sleep 60") do |r, w, holder|
      fztea = nil
      Timeout.timeout(30) do
        port = r.gets[%r{/dev/\S+}]
        fztea = spawn bin/"fztea", "--port", port, [:out, :err] => log.to_s
        w.write "\r\n\r\n>: "
        request << r.readpartial(64) until request.include?("\r")
        w.write "device is locked\r"
        _, status = Process.wait2(fztea)
      end
    ensure
      Process.kill("KILL", fztea) if fztea && status.nil?
      Process.kill("KILL", holder)
      r.close
      w.close
      Process.wait(fztea) if fztea && status.nil?
      Process.wait(holder)
    end
    assert_equal 1, status.exitstatus
    assert_equal "start_rpc_session\r", request
    assert_match "could not open serial conn: device is locked", log.read
    refute_match "panic", log.read
  end
end
