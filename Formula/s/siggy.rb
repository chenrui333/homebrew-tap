class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.17.1.tar.gz"
  sha256 "98b601c2be22c4444fbac86da05a7951209c6b22b5bd0ff0ee1190f5c2def342"
  license "GPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "469a1062d464953984d1e40cddafbc56634f38a7088ee3ee28a89e8e282e5297"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "97e5f1f790763c1ca1e0fd03c6acd4f1ef2d13aac714e99c5e2584afa0afe696"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "38ce267d3fd82d1ef9cfa5039c3b33a0a6183050d991991e85ce65e85820a4be"
    sha256 cellar: :any,                 arm64_linux:   "f875c555b49510aa7eeb074fa0607a4c675193c5c02e35a69883fabdc756cc4e"
    sha256 cellar: :any,                 x86_64_linux:  "f0af89024389694bb1ff249b80889b07729f5beda61d9a8046c11410cdc934b3"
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
