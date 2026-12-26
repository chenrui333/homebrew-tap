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

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e1e96c978a1d30771a58f785e19d98e8579210ee2e93f3bdb8571dc3d88f49d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d6702ccf9d10e8a04c33cc847a2ad563ae94e2533216cf32dcda1a7a48159082"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "33942bfef9857392658c409976f22053778dc989ceb23f8c42ad390dd1cfa546"
    sha256 cellar: :any,                 arm64_linux:   "379e07374af7623eeef59f6af37f9731929fc76150a38a9903a32621c2afaef9"
    sha256 cellar: :any,                 x86_64_linux:  "1c1389bb84199211fbe1cc71cc1ba82cfff2ad5adaec830f0568dc9b37df01f4"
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
