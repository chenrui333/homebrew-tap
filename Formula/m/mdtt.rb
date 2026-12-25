class Mdtt < Formula
  desc "Markdown table editor for the terminal"
  homepage "https://github.com/szktkfm/mdtt"
  url "https://github.com/szktkfm/mdtt/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "b0192828d0682eb270d1b482d1fee7641ef1f7804395ccf538751173715d9852"
  license "MIT"
  head "https://github.com/szktkfm/mdtt.git", branch: "main"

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
        sleep 2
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
