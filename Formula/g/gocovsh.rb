class Gocovsh < Formula
  desc "Explore Go coverage reports in the terminal"
  homepage "https://github.com/orlangure/gocovsh"
  url "https://github.com/orlangure/gocovsh/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "d0076556bb6762a9bd75ae5f50d99ea6806673e9302b2629bc53eb35abae8cd7"
  license "GPL-3.0-only"
  head "https://github.com/orlangure/gocovsh.git", branch: "master"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/gocovsh --version")

    (testpath/"go.mod").write "module example.com/brew\n"
    (testpath/"coverage.out").write <<~EOS
      mode: set
      example.com/brew/hello.go:3.14,5.2 1 1
      example.com/brew/hello.go:7.14,9.2 1 0
    EOS
    output = +""
    PTY.spawn({ "TERM" => "screen-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/gocovsh --profile coverage.out") do |reader, writer, _pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("50.00%")
        writer.write "q"
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    end
    assert_match "hello.go", output
    assert_match "50.00%", output
  end
end
