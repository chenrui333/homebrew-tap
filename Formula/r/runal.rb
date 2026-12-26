class Runal < Formula
  desc "Text-based creative coding environment for the terminal"
  homepage "https://empr.cl/runal/"
  url "https://github.com/emprcl/runal/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "32b674961fe6dff3b8f8fac8a584d080f311f2a85797817ebf83c553befa7f4a"
  license "MIT"
  head "https://github.com/emprcl/runal.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6975d9426072fac9ecf50d7e0887234c5a1f5a6ab255cbae56bb4cb9cef7dda4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d692cf824ec3694d696b3d17b4ccaf75efe6278b48063bb121fb5c92df2d6033"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d692cf824ec3694d696b3d17b4ccaf75efe6278b48063bb121fb5c92df2d6033"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "944623ddb819bad2b07aa43e58f57266b128c64b708948e0496de24fd4931475"
    sha256 cellar: :any,                 x86_64_linux:  "69b0650d1a34ecbcf4aa19381b0951ede807bc204fa34da9e590edf71cd71336"
  end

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
