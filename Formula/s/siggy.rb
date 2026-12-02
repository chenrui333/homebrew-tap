class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.16.1.tar.gz"
  sha256 "82a2b00d2d15bf27b562618a5503e18029ed38e71d3379cf7e2f6d68ad80bd74"
  license "GPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "af748efdcf4688c2ec9427aa4df09325c9a1291b4074d40db07bdb62a40ea6c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e1624518ea85720084348380862e424b9ff68b66bed2d7dc6ec1306dfa1651e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4f9067e406a34b6381cf48ac9b43814a25b55760f1a4520c965ced49cc63d794"
    sha256 cellar: :any,                 arm64_linux:   "6f12d06975826ec613dd8ccbb000c247fb48e57ca246163f0b61d97368781d35"
    sha256 cellar: :any,                 x86_64_linux:  "f8bbcf9ec15d132c8616ad448cbd00934f286530fe78e9e91c1e9bca2bcc5a51"
  end

  depends_on "rust" => :build
  depends_on "signal-cli"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
    depends_on "libxcb"
    depends_on "libxkbcommon"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.

    log = testpath/"siggy-demo.log"
    in_r, in_w = IO.pipe
    script_args = if OS.mac?
      ["script", "-q", log, bin/"siggy", "--demo"]
    else
      ["script", "-q", "-c", "#{bin}/siggy --demo", log]
    end

    pid = spawn({ "TERM" => "xterm-256color" }, *script_args, in: in_r, out: File::NULL, err: File::NULL)
    in_r.close
    sleep 2
    in_w.write("\u0003")
    in_w.close
    Process.wait(pid)

    assert_match "siggy (4)", log.read
  end
end
