class Vectro < Formula
  desc "RPN calculator for the terminal"
  homepage "https://github.com/gurgeous/vectro"
  url "https://github.com/gurgeous/vectro/archive/refs/tags/0.1.0.tar.gz"
  sha256 "9ac62779ebb7154a39dfb5ab7aaf58430ee247cf4d512f5bd0a8f8ede018cccb"
  license "MIT"
  head "https://github.com/gurgeous/vectro.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd"
  end

  test do
    require "pty"
    require "timeout"
    require "yaml"

    assert_match version.to_s, shell_output("#{bin}/vectro --version")

    state = testpath/"config/vectro/state.yml"
    state.write <<~YAML
      version: 1
      stack: ["2", "3"]
      history: []
    YAML
    output = +""
    PTY.spawn({ "TERM" => "screen-256color", "XDG_CONFIG_HOME" => "#{testpath}/config" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/vectro") do |reader, writer, _pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("history")
        writer.write "+"
        output << reader.readpartial(4096) until output.include?("2 + 3 = 5")
        # Quitting saves the stack and history.
        writer.write "q"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    end
    saved = YAML.safe_load(state.read)
    assert_equal ["5"], saved["stack"]
    assert_equal ["2 + 3 = 5"], saved["history"]
  end
end
