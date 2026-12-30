class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.20.0.tar.gz"
  sha256 "a08174d2ef4afaf8eb26dab097c9eb92161aaee67f415a3e95f8831e91e6a4a5"
  license "AGPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ac27858d516f8a7217c9c34267f07ebe56cbce628857eb13324d16ca7ab3ba97"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cdd1f1dcc20986c33cc9a6fca271006317e94f523d2c8a06570dcfa3a4b3deaa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1c388243a4cbd56696baaa464700d9e60088ab16f3459ec74235a41dea1f0c80"
    sha256 cellar: :any,                 arm64_linux:   "d0f8a694bcbcf8a460dbf4cef5193595cf5400f955d18d95946c6c73d641477a"
    sha256 cellar: :any,                 x86_64_linux:  "245022e080ac07ea0fd8eb34fe11709a9b144033622e051bc3e47b1aa69dfc07"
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
