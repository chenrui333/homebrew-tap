class Fm < Formula
  desc "Terminal file manager with file previews"
  homepage "https://github.com/mistakenelf/fm"
  url "https://github.com/mistakenelf/fm/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "9ede202ab43aa810829a514695cd6b7e73fa81ee022b8f297eb66c23ce65c2ff"
  license "MIT"
  head "https://github.com/mistakenelf/fm.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"fm", shell_parameter_format: :cobra)
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/fm --version")

    (testpath/"files/brew.txt").write "homebrew\n"
    args = "--start-dir #{testpath}/files --selection-path #{testpath}/selection.txt"
    output = +""
    PTY.spawn({ "TERM" => "screen-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/fm #{args}") do |reader, writer, _pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("brew.txt")
        # Write the path of the selected item and quit.
        writer.write "W"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    end
    assert_match "brew.txt", (testpath/"selection.txt").read
  end
end
