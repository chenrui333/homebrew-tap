class Eddy < Formula
  desc "Simple and fast file encryption"
  homepage "https://github.com/70sh1/eddy"
  url "https://github.com/70sh1/eddy/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "72278f2fabccc8e88ff454e4ddc2d5df95c3af0c65c671eb48584cbc44f2cb15"
  license "MIT"
  head "https://github.com/70sh1/eddy.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/eddy --version")

    # The progress bars need a terminal.
    run_eddy = lambda do |password, command, file|
      output = +""
      options = "--no-emoji --unsafe-password #{password}"
      PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
                "stty cols 120 rows 40; exec #{bin}/eddy #{options} #{command} #{file}") do |reader, writer, pid|
        Timeout.timeout(60) { loop { output << reader.readpartial(4096) } }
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
      output
    end

    secret = testpath/"secret.txt"
    encrypted = testpath/"secret.txt.eddy"
    secret.write "homebrew"
    run_eddy.call("correct-horse", "encrypt", "secret.txt")
    assert_path_exists encrypted
    refute_includes encrypted.binread, "homebrew"

    secret.unlink
    assert_match "incorrect password", run_eddy.call("wrong-horse", "decrypt", "secret.txt.eddy")
    refute_path_exists secret

    run_eddy.call("correct-horse", "decrypt", "secret.txt.eddy")
    assert_equal "homebrew", secret.read
  end
end
