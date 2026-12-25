class Servitor < Formula
  desc "Fediverse client for the terminal that needs no account or server"
  homepage "https://github.com/BentonEdmondson/servitor"
  url "https://github.com/BentonEdmondson/servitor/archive/refs/tags/v3.tar.gz"
  sha256 "79f1ffe09f55f37c7969d8c50743eb1b934d97d5dd077f6f29b8196300a0cb5c"
  license "GPL-3.0-only"
  head "https://github.com/BentonEdmondson/servitor.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    require "pty"
    require "timeout"

    ENV["XDG_CONFIG_HOME"] = testpath.to_s
    assert_match "Servitor v#{version}", shell_output(bin/"servitor", 1)

    output = +""
    PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 40; exec #{bin}/servitor feed brew") do |reader, writer, pid|
      Timeout.timeout(30) { loop { output << reader.readpartial(4096) } }
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      reader.close
      writer.close
      Process.wait(pid)
    end
    assert_match "failed to open feed: brew is not a known feed", output
    refute_match "panic", output

    (testpath/"servitor/config.toml").write <<~TOML
      [style.colors]
      primary = "green"
    TOML
    assert_match "key style.colors.primary is invalid", shell_output("#{bin}/servitor feed brew 2>&1", 1)
  end
end
