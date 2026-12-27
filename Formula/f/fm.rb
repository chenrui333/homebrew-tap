class Fm < Formula
  desc "Terminal file manager with file previews"
  homepage "https://github.com/mistakenelf/fm"
  url "https://github.com/mistakenelf/fm/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "9ede202ab43aa810829a514695cd6b7e73fa81ee022b8f297eb66c23ce65c2ff"
  license "MIT"
  head "https://github.com/mistakenelf/fm.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "56dbc37fa6d0c19b1b114add74b6a958816d8f5c1a48f0b8c3b6394daca6c995"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "698c904a8f4a556797b6389543702acc5f34f3a28e43a4d68bab296fa7dcf31d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "698c904a8f4a556797b6389543702acc5f34f3a28e43a4d68bab296fa7dcf31d"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8cb30fd2a43a3d124a5c541a10d3add1c7418b16f65ddb3bd2d08627ca4eca01"
    sha256 cellar: :any,                 x86_64_linux:  "ee9e8b9a3efce2e7acdc8cebe3cd9b3a147859bd5dc153f2824bd653c4b42978"
  end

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
              "stty cols 120 rows 40; exec #{bin}/fm #{args}") do |reader, writer, pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("brew.txt")
        # Write the path of the selected item and quit.
        writer.write "W"
        loop { output << reader.readpartial(4096) }
      end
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
    assert_match "brew.txt", (testpath/"selection.txt").read
  end
end
