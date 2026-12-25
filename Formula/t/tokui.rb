class Tokui < Formula
  desc "Interactive TUI for visualizing code statistics"
  homepage "https://github.com/zdyxry/tokui"
  url "https://github.com/zdyxry/tokui/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "e5c586d219073f3b21b3557ab9ac8ee6bcbde861a95a547676f53cd558b7a807"
  license "MIT"
  head "https://github.com/zdyxry/tokui.git", branch: "main"

  depends_on "go" => :build
  depends_on "tokei"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Drop the bundled prebuilt tokei binaries; an empty file disables the embedded fallback.
    buildpath.glob("internal/binaries/embed/*/tokei.gz").each { |file| file.atomic_write "" }

    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"tokui", shell_parameter_format: :cobra)
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/tokui --version")

    (testpath/"src/hello.py").write "print('homebrew')\n"
    output = +""
    PTY.spawn({ "TERM" => "screen-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/tokui #{testpath}/src") do |reader, writer, _pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("hello.py")
        writer.write "q"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    end
    assert_match "hello.py", output
    assert_match "Python", output
  end
end
