class Pkgtop < Formula
  desc "Interactive package manager and resource monitor for Linux distributions"
  homepage "https://github.com/orhun/pkgtop"
  url "https://github.com/orhun/pkgtop/archive/refs/tags/2.5.1.tar.gz"
  sha256 "3d8f1cd812fd2243fbf749ab03201bb86b9967cefd5d58cea456cdfcccfd416e"
  license "GPL-3.0-only"
  head "https://github.com/orhun/pkgtop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "dca9de35f8f727e36ccaadc19e5cb1b9e4014553d3f06289d8362b192c82bf06"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "a77c56be26e14699437f4cbedd239f00f5799e6b769657b6c84d7f76ee1489e0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "3d0acf935feaad2f9aa890c3c8d92616eb77ff53272315547cb204d4fc6f5f94"
  end

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd"
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/pkgtop -v")
    assert_match "color not supported", shell_output("#{bin}/pkgtop -c invalid")

    # Stand in for the Debian package database that pkgtop queries.
    (testpath/"bin/dpkg-query").write <<~SH
      #!/bin/sh
      echo "brewtest-package;1.2.3;2048;Package for testing"
    SH
    chmod 0755, testpath/"bin/dpkg-query"
    ENV.prepend_path "PATH", testpath/"bin"

    output = +""
    PTY.spawn({ "TERM" => "xterm" }, "/bin/sh", "-c",
              "stty cols 160 rows 48; exec #{bin}/pkgtop -d debian") do |reader, writer, pid|
      Timeout.timeout(30) do
        loop do
          output << reader.readpartial(4096)
          next unless output.include?("brewtest-package")

          writer.write "q"
          break
        end
        loop { output << reader.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      Process.kill("TERM", pid)
      reader.close
      writer.close
      Process.wait(pid)
    end
    assert_match "brewtest-package", output
    refute_match "panic", output
  end
end
