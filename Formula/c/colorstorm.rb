class Colorstorm < Formula
  desc "TUI to create color themes for Vim, VSCode and Sublime Text"
  homepage "https://github.com/benbusby/colorstorm"
  url "https://github.com/benbusby/colorstorm/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "49cd30ad2d0680f9f027633fafb691730fce21a9ab337cc9407e0186d00d8964"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0744ea4511b2d4e422ff0874420b37ef1a0d93ee86fe8295f3935ff4b4ae976c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "450654e63c2a91fd0e0f4c74a83aae7f774e4a74d5375e7c39710fbe8dba81a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "450654e63c2a91fd0e0f4c74a83aae7f774e4a74d5375e7c39710fbe8dba81a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "bc7afafcef844c53f2912a181b7eae824651eed85de036dbb63511bbfed43ab9"
    sha256 cellar: :any,                 x86_64_linux:  "56f7debcbcaaa6d45e461dbdd7f32a2f78de460983529c2ea8e1327bc4e580bd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  def caveats
    <<~EOS
      The upstream project is archived, so colorstorm will not receive further updates.
    EOS
  end

  test do
    require "json"
    require "pty"
    require "timeout"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"broken.json").write "{"
    assert_match "Error reading theme file", shell_output("#{bin}/colorstorm -f broken.json 2>&1", 1)

    colors = %w[background foreground function constant keyword comment number string type]
    theme = colors.each_with_index.to_h { |name, i| [name, "#12345#{i}"] }
    (testpath/"theme.json").write theme.merge(name: "Homebrew").to_json

    output = +""
    PTY.spawn({ "TERM" => "screen-256color" }, "/bin/sh", "-c",
              "stty cols 120 rows 60; exec #{bin}/colorstorm -f theme.json") do |r, w, pid|
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("Generate Theme")
        w.write "\x03"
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
    screen = output.gsub(/\e\[[0-9;?]*[A-Za-z]/, "")
    assert_match "Homebrew", screen
    assert_match(/Keyword\s+\[#123454\]/, screen)
  end
end
