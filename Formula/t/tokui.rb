class Tokui < Formula
  desc "Interactive TUI for visualizing code statistics"
  homepage "https://github.com/zdyxry/tokui"
  url "https://github.com/zdyxry/tokui/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "e5c586d219073f3b21b3557ab9ac8ee6bcbde861a95a547676f53cd558b7a807"
  license "MIT"
  head "https://github.com/zdyxry/tokui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8a3aaec02fe99447d14ef9fdafee5b3d4ce7fb6abec2b06282397320495b9044"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "89e44d4aecd1555e843f2fcfd6889787dd1460237c9b26defb2b2d96805785cb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "89e44d4aecd1555e843f2fcfd6889787dd1460237c9b26defb2b2d96805785cb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4a61cfad8f4bb34f915b5b826b4ebf97246a6a7c6b146b2b81f35a4629511b8f"
    sha256 cellar: :any,                 x86_64_linux:  "3433d9c753e9f119ad87832c96ae22ae156a9dc9f0ad29c21de47bcf16da6a55"
  end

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
              "stty cols 120 rows 40; exec #{bin}/tokui #{testpath}/src") do |reader, writer, pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("hello.py")
        writer.write "q"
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
    assert_match "hello.py", output
    assert_match "Python", output
  end
end
