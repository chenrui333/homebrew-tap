class Sizeof < Formula
  desc "Show the size of strings, files and web pages in bytes"
  homepage "https://github.com/zackproser/sizeof"
  url "https://github.com/zackproser/sizeof/archive/8b01a4a65383ac31d8a97e2d6101f384c38e28a2.tar.gz"
  version "0.0.0"
  sha256 "d350ca221f7f28d886188a8fbe0873382161b6f4b081d41babca2f149a3e9b0f"
  # Declared in README.md. The LICENSE file it links to is missing upstream.
  license "MIT"
  head "https://github.com/zackproser/sizeof.git", branch: "main"

  livecheck do
    skip "no tagged releases"
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "59f6aae885c9be1d033aab0021c8dd7a97aef38e7759d8ee8df7404e293e4353"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "16f2fdb7b2ae9d6166d7660dc19586fbd03c6b04ba6ed28410227b31f477ec4e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "16f2fdb7b2ae9d6166d7660dc19586fbd03c6b04ba6ed28410227b31f477ec4e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3bb6cc408fa321a847e02cc09730d28f70bd02436becbedadb9f0730906dc888"
    sha256 cellar: :any,                 x86_64_linux:  "f5a8681ee7292f5b92ba5c89af60474697a73e4e326a9dd021a9eb82e1d4691e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # TODO: Remove both changes once upstream merges https://github.com/zackproser/sizeof/pull/2
    inreplace "main.go" do |s|
      # The README documents file paths, but their text is measured instead of the file.
      s.gsub! "\t\t\t} else {\n\t\t\t\tsize = len(input)", <<~GO.gsub(/^/, "\t\t\t").chomp
        } else if info, statErr := os.Stat(input); statErr == nil && info.Mode().IsRegular() {
        \tsize = int(info.Size())
        \texplanation = "this file"
        } else {
        \tsize = len(input)
      GO
      # Exit after showing the result instead of waiting for Escape.
      s.gsub! "\t\t\t\tm.mu.Unlock()\n\t\t\t\treturn nil", "\t\t\t\tm.mu.Unlock()\n\t\t\t\treturn tea.Quit()"
      s.gsub! "\t\t})\n\n\t\treturn nil\n\t}\n", "\t\t})\n\n\t\treturn tea.Quit()\n\t}\n"
    end

    system "go", "build", *std_go_args
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    assert_match "Please provide at least one string or URL", shell_output(bin/"sizeof", 1)

    (testpath/"beer.txt").write "a" * 4321
    output = +""
    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color", "NO_COLOR" => "1" }, "/bin/sh", "-c",
                          "stty rows 40 cols 160; exec #{bin}/sizeof homebrew beer.txt")
    begin
      # The output ends only when sizeof exits by itself.
      Timeout.timeout(30) { loop { output << r.readpartial(4096) } }
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill "KILL", pid
      rescue Errno::ESRCH
        nil
      end
      r.close
      w.close
      Process.wait pid
    end
    assert_match(/homebrew\s+8\s/, output)
    assert_match(/beer\.txt\s+4321\s/, output)
  end
end
