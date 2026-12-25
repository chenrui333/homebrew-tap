class LeanTui < Formula
  desc "Terminal viewer for Lean 4 proofs and programs"
  homepage "https://codeberg.org/wvhulle/lean-tui"
  url "https://codeberg.org/wvhulle/lean-tui/archive/lean-tui-v1.2.0.tar.gz"
  sha256 "3fd531d95a20a634681e53b694f185f6b4dbf02ba4ba7e92d19487d93d7dcbb9"
  license "MIT"

  livecheck do
    url "https://codeberg.org/wvhulle/lean-tui.git"
    regex(/^(?:lean-tui[._-])?v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "rust" => :build

  # The build generates the protocol types from the schema of the Lean-Prism back end.
  resource "protocol-schema" do
    url "https://codeberg.org/wvhulle/lean-prism/raw/commit/46d475b96c9725d8bd12bcc14a042ad9f46379e2/protocol-schema.json"
    version "20261030"
    sha256 "200c03d82e26e5af1525093c4208a8f9e6be5e0755914eb197edbe4f2c746dd2"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    resource("protocol-schema").stage buildpath/"schema"
    ENV["LEAN_DAG_SCHEMA"] = buildpath/"schema/protocol-schema.json"
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/lean-tui --version")

    output = +""
    r, w, pid = PTY.spawn({ "TERM" => "xterm-256color" }, "/bin/sh", "-c",
                          "stty rows 45 cols 140; exec #{bin}/lean-tui --port 9800")
    begin
      Timeout.timeout(30) do
        output << r.readpartial(4096) until output.include?("127.0.0.1:9800")
      end
    rescue EOFError, Errno::EIO, Timeout::Error
      nil
    ensure
      Process.kill "KILL", pid
      r.close
      w.close
      Process.wait pid
    end
    assert_match "127.0.0.1:9800", output
  end
end
