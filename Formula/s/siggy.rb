class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.22.0.tar.gz"
  sha256 "f45a88a3630897d70130b8d3caa060293d58d1214def261e68e993e77013626a"
  license "AGPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ddd0e37eac69534c45704b1dfdd06cdc677e7d36d53757a108434447de2011bf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "632c06086773855ad227db6bbce6364e1626c0e34fbe478e75fd33becf644d0f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "076bd4d61d70162979677481469b5f6016c1b8ebbae8629cfba8b983bbb50dfc"
    sha256 cellar: :any,                 arm64_linux:   "9358703bfa60356bb712f13fb9978645d2febecddaf6905688c86de8aee374f4"
    sha256 cellar: :any,                 x86_64_linux:  "7be5fd5fdf958a99cb6764785f6b03390c7305d65513760e26a2b845fa2ca003"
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
