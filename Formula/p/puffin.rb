class Puffin < Formula
  desc "Terminal dashboard for hledger"
  homepage "https://github.com/siddhantac/puffin"
  url "https://github.com/siddhantac/puffin/archive/refs/tags/v2.1.5.tar.gz"
  sha256 "cfcb3306d55b81725808f83b973f08823d3ec74cf56ca42b309da8d661641c26"
  license "MIT"
  head "https://github.com/siddhantac/puffin.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8bbc4bb08f993d3328f1dcfae84889bb29dd0f5b96e0fcea3a0cf576161ca3f1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c04750be7b64d39328ab74f17c8e6a9c6ca7ed8ac2adb4da0bbea43f5ca2b953"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c04750be7b64d39328ab74f17c8e6a9c6ca7ed8ac2adb4da0bbea43f5ca2b953"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "cf705fb4b54ea7780cfd65967557563a72ff6b837717d2da42af2eafe439da58"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1c330c96e085982408b153a05b7572a13a7ba97a971511fe08642c0328bb7d0f"
  end

  depends_on "go" => :build
  depends_on "hledger"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X github.com/siddhantac/puffin/ui.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    require "pty"
    require "timeout"

    (testpath/"brew.journal").write <<~EOS
      2024-01-02 Groceries
          expenses:food     $25
          assets:cash      $-25
    EOS
    (testpath/"config.json").write <<~JSON
      {
        "startDate": "2024",
        "reports": [{ "name": "accounts", "cmd": "hledger accounts", "locked": true }]
      }
    JSON

    # The version is only shown in the header of the terminal UI.
    output = +""
    env = { "TERM" => "screen-256color", "LEDGER_FILE" => (testpath/"brew.journal").to_s }
    PTY.spawn(env, "/bin/sh", "-c",
              "stty cols 120 rows 40; exec #{bin}/puffin -cfg config.json") do |reader, writer, pid|
      Timeout.timeout(60) do
        output << reader.readpartial(4096) until output.include?("expenses:food")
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
    assert_match "Puffin v#{version}", output
    assert_match "assets:cash", output
  end
end
