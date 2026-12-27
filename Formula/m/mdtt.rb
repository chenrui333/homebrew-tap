class Mdtt < Formula
  desc "Markdown table editor for the terminal"
  homepage "https://github.com/szktkfm/mdtt"
  url "https://github.com/szktkfm/mdtt/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "b0192828d0682eb270d1b482d1fee7641ef1f7804395ccf538751173715d9852"
  license "MIT"
  head "https://github.com/szktkfm/mdtt.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "45b79aa6eb849f5a0277d10e2cf8ef9714a1b9c8f566c0167e7c9abd3a376230"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2694328db80fcf4e6c58ec26831a406fd3e7f6fa6bae0585da2f904935d53a3e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2694328db80fcf4e6c58ec26831a406fd3e7f6fa6bae0585da2f904935d53a3e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d52381c2497999c449b6db609ea7cc0a3b2e512a3fbc1bfc07611a10c6383ad8"
    sha256 cellar: :any,                 x86_64_linux:  "cc49406fd5d5fa1837a05cf65b8c813233d9317d9cbaf2e1c8eaa10646c5e261"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/mdtt"
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    table = testpath/"table.md"
    table.write <<~MARKDOWN
      # Stock

      | name | qty |
      | --- | --- |
      | pear | 3 |
      | fig | 12 |
    MARKDOWN

    # Clear the first cell, then quit to save the table in place.
    output = +""
    PTY.spawn({ "TERM" => "screen-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/mdtt --inplace table.md") do |reader, writer, pid|
      Timeout.timeout(60) do
        output << reader.readpartial(4096) until output.include?("fig")
        writer.write "x"
        # The selected cell is drawn blank once the key has taken effect.
        output << reader.readpartial(4096) until output.match?(/m {6}\e\[0m 3 /)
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

    contents = table.read
    assert_match "# Stock", contents
    assert_match(/^\| fig +\| 12 +\|$/, contents)
    refute_match "pear", contents
  end
end
