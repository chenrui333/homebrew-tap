class GhReponark < Formula
  desc "Explore and audit settings across your GitHub repositories"
  homepage "https://github.com/admcpr/gh-reponark"
  url "https://github.com/admcpr/gh-reponark/archive/refs/tags/v1.0.8.tar.gz"
  sha256 "3b200d6b388111959763dbe788d8d2deb5a0e742f9d2a8546f8838badd62a729"
  license "MIT"
  head "https://github.com/admcpr/gh-reponark.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0764f932beaa5e64544e476bcf3cd03fdbae713c6d46cc8f3b263b040e52ea3d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b6be61f1fe4b790aa9725101ae5860b2134d7a785f73d46e81831203b7d96a3e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b6be61f1fe4b790aa9725101ae5860b2134d7a785f73d46e81831203b7d96a3e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "880d4708e8d148b5c73bb3131a49e0101790ba8534aaea0949f4cd2b31473174"
    sha256 cellar: :any,                 x86_64_linux:  "a58869860826de104ec310c5a8292ae967ef26b92c1f67a41cfd9e86fa2bdb36"
  end

  depends_on "go" => :build
  depends_on "gh"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}")
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/gh-reponark --version")
    assert_match 'unknown flag "--invalid"', shell_output("#{bin}/gh-reponark --invalid 2>&1", 2)

    # The demo mode lists built-in sample accounts without contacting GitHub.
    output = +""
    PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/gh-reponark --demo") do |r, w, pid|
      Timeout.timeout(20) do
        loop do
          output << r.readpartial(4096)
          next unless output.match?(/nightshade/i)

          w.write "\x03"
          break
        end

        loop { output << r.readpartial(4096) }
      rescue EOFError, Errno::EIO
        nil
      ensure
        begin
          Process.kill("KILL", pid)
        rescue Errno::ESRCH
          nil
        end
        # macOS cannot reap a child with unread PTY output, so close both ends first.
        r.close
        w.close
        Process.wait(pid)
      end
    end
    assert_match(/nightshade/i, output)
  end
end
