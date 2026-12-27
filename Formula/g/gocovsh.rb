class Gocovsh < Formula
  desc "Explore Go coverage reports in the terminal"
  homepage "https://github.com/orlangure/gocovsh"
  url "https://github.com/orlangure/gocovsh/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "d0076556bb6762a9bd75ae5f50d99ea6806673e9302b2629bc53eb35abae8cd7"
  license "GPL-3.0-only"
  head "https://github.com/orlangure/gocovsh.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b7e89d93c78d5dce659614fe04454221317ecc8c3c6dabc4989d86f373fabf55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "afd74747058592f9334af8c16dc4c1529f7bb8f633d9240f2ddf07a1e65dae07"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "afd74747058592f9334af8c16dc4c1529f7bb8f633d9240f2ddf07a1e65dae07"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b8cd39883bb7dafe9d1b91433fcb9b1667ccddddfb455e70c4857b6f70dd67b3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "2f2327313b91d4e7110a298e44057f030c8b9454e3299aef7652b05d6e1b6c89"
  end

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
              "stty cols 120 rows 40; exec #{bin}/gocovsh --profile coverage.out") do |reader, writer, pid|
      Timeout.timeout(30) do
        output << reader.readpartial(4096) until output.include?("50.00%")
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
    assert_match "hello.go", output
    assert_match "50.00%", output
  end
end
