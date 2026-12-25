class Sigrs < Formula
  desc "Interactive grep for streaming input"
  homepage "https://github.com/ynqa/sig"
  url "https://github.com/ynqa/sig/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "dddd088437bed79432642d88782126ea23062ad52752eabb7724d32686db2d8b"
  license "MIT"
  head "https://github.com/ynqa/sig.git", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    # The `sig` command name is already used by the Solana client formula in this tap.
    mv bin/"sig", bin/"sigrs"
  end

  def caveats
    <<~EOS
      The upstream `sig` command is installed as `sigrs`.
    EOS
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/sigrs --version")

    (testpath/"feed.sh").write <<~SH
      echo hidden-line
      echo brew-match
      sleep 5
    SH

    command = "#{bin}/sigrs --query m.tch --cmd 'sh feed.sh'"
    output = +""
    PTY.spawn("/bin/sh", "-c", "stty cols 120 rows 40; exec #{command}") do |r, w, pid|
      Timeout.timeout(30) do
        loop do
          output << r.readpartial(4096)
          next unless output.gsub(/\e\[[0-9;?]*[A-Za-z]/, "").include?("brew-match")

          w.write "\x03"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("TERM", pid)
        rescue Errno::ESRCH
          nil
        end
      end
    end

    plain_output = output.gsub(/\e\[[0-9;?]*[A-Za-z]/, "")
    assert_match "brew-match", plain_output
    refute_match "hidden-line", plain_output
  end
end
