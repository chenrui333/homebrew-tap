class Runal < Formula
  desc "Text-based creative coding environment for the terminal"
  homepage "https://empr.cl/runal/"
  url "https://github.com/emprcl/runal/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "32b674961fe6dff3b8f8fac8a584d080f311f2a85797817ebf83c553befa7f4a"
  license "MIT"
  head "https://github.com/emprcl/runal.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    # The CLI is a separate module that upstream builds without the workspace.
    ENV["GOWORK"] = "off"
    cd "cmd/runal" do
      system "go", "mod", "download"
    end
  end

  def install
    ENV["GOWORK"] = "off"
    cd "cmd/runal" do
      system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
    end
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output(bin/"runal")
    assert_match "sketch file missing.js does not exist", shell_output("#{bin}/runal -f missing.js", 1)

    (testpath/"sketch.js").write <<~JS
      function setup(c) { c.saveCanvasToText("canvas.txt"); }
      function draw(c) { c.text("Hello from Homebrew", 2, 1); }
    JS

    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 80 rows 24; exec #{bin}/runal -f sketch.js") do |reader, writer, pid|
      Timeout.timeout(30) do
        reader.readpartial(4096) until (testpath/"canvas.txt").exist?
        writer.write "\u0003"
        loop { reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      Process.kill("TERM", pid)
      reader.close
      writer.close
      Process.wait(pid)
    end
    assert_match(/^  Hello from Homebrew/, (testpath/"canvas.txt").read)
  end
end
