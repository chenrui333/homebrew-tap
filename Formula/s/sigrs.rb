class Sigrs < Formula
  desc "Interactive grep for streaming input"
  homepage "https://github.com/ynqa/sig"
  url "https://github.com/ynqa/sig/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "dddd088437bed79432642d88782126ea23062ad52752eabb7724d32686db2d8b"
  license "MIT"
  head "https://github.com/ynqa/sig.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6d7e0fd22514f25c317d2f5aea682ff517903e1ec68379f8786422d4e9a23774"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9b40adcfccc540ea7c01b4bc87a4619119fbe973bafafd25162d29602878de2b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fa2cedbac75243ecf742d83ba9dfb7dfd7c31465f03cf214dca201b1179e2d3e"
    sha256 cellar: :any,                 arm64_linux:   "19b0c237e1e856406aec64d7527d5cfdffa4657f67d68b5ef113174eea4be292"
    sha256 cellar: :any,                 x86_64_linux:  "b0ae5c3283b13127f3c71b2e8416c99bee421ebd7b8bdbfd6719c29797d74e9f"
  end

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
      # Keep the stream open until the test is done.
      until [ -e done ]; do sleep 1; done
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
        touch "done"
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
        r.close
        w.close
        Process.wait(pid)
      end
    end

    plain_output = output.gsub(/\e\[[0-9;?]*[A-Za-z]/, "")
    assert_match "brew-match", plain_output
    refute_match "hidden-line", plain_output
  end
end
