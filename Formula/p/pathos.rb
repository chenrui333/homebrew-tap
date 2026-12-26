class Pathos < Formula
  desc "TUI for editing the PATH environment variable"
  homepage "https://github.com/chip/pathos"
  url "https://github.com/chip/pathos/archive/refs/tags/v0.0.46.tar.gz"
  sha256 "9b3e3f87f812d1e7b57fef454c518a043cc212b58e06ca6fe83590b7cf591d80"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cdbd51be21c6f456dd4b4a860302535af2eb770dc112c2d061ffe45df8dd2753"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bb6dc60c14b01b4f1d517b0084e9244b9971baf540a8df6281b8b19b7846ef40"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bb6dc60c14b01b4f1d517b0084e9244b9971baf540a8df6281b8b19b7846ef40"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "58a40c96c24280e851480edbab40299f5b860cd4c1dd994584e97280c0440f31"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "dc2f062cd8d06805b3f1766934a57428d8e37c4394f2ac90df9a59c8e6dfa0a2"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The release archive contains a prebuilt executable.
    rm "pathos"

    # Upstream is archived, so these fixes cannot be sent there.
    inreplace "pathos.go" do |s|
      # Quote the saved value. Otherwise a space cuts PATH short and shell characters run when it is sourced.
      s.gsub! 'data := "export PATH=" + strings.Join(s, ":")',
              %q(data := "export PATH='" + strings.ReplaceAll(strings.Join(s, ":"), "'", `'\\\\''`) + "'\n")
      # Treat N and S as text while a new path is being typed.
      s.gsub! "case key.Matches(msg, keys.NewPath):",
              "case m.state == listView && key.Matches(msg, keys.NewPath):"
      s.gsub! "case key.Matches(msg, keys.SaveShellSource):",
              "case m.state == listView && key.Matches(msg, keys.SaveShellSource):"
    end

    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  def caveats
    <<~EOS
      The upstream project is archived, so pathos will not receive further updates.

      pathos saves the edited PATH to ~/pathos.sh. Load it with:
        source ~/pathos.sh
    EOS
  end

  test do
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    paths = "/usr/bin:/bin:/homebrew/missing"
    added = "/NS dir's $(touch injected)"
    saved = testpath/"pathos.sh"
    output = +""
    PTY.spawn({ "PATH" => paths, "TERM" => "screen-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 50; exec #{bin}/pathos") do |r, w, pid|
      Timeout.timeout(60) do
        output << r.readpartial(4096) until output.include?("/homebrew/missing")
        w.write "N"
        output << r.readpartial(4096) until output.include?("Enter directory")
        # Send single keys, because pathos only checks its shortcuts against one key at a time.
        added.each_char do |char|
          w.write char
          sleep 0.05
        end
        w.write "\r"
        output << r.readpartial(4096) until output.include?("> #{added}")
        w.write "S"
        sleep 0.1 until saved.exist? && !saved.empty?
        w.write "q"
        loop { output << r.readpartial(4096) }
      end
    rescue EOFError, Errno::EIO
      nil
    ensure
      begin
        Process.kill("KILL", pid)
      rescue Errno::ESRCH
        nil
      end
      # Unread output blocks reaping on macOS until both ends are closed.
      r.close
      w.close
      Process.wait(pid)
    end

    assert_equal "#{added}:#{paths}", shell_output("/bin/sh -c '. ./pathos.sh; printf %s \"$PATH\"'")
    refute_path_exists testpath/"injected"
  end
end
