class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.17.0.tar.gz"
  sha256 "ced96e763ba83bf4c47f076a00fa9a26eceb9b87c15f121ca936b7771120a6cb"
  license "GPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4f53a5135cab0917bbb71fb233cf517fb8f751b9295056caf4a532417ec40838"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "02bad108c234be87a4abe24dfa6c2f09163ed65d117053de3be1c1e87ac1e1fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "200ed8b70431d604446ee34fa925e4de95446f04fce9dfc53297ddc39089f1e7"
    sha256 cellar: :any,                 arm64_linux:   "5f4bd293dfdbfa12d8ea8db39983e12bca8ce0aab6d25f4b8be0435ca417917c"
    sha256 cellar: :any,                 x86_64_linux:  "b245b0fb309a3f344e1e19b2b1e3baefbdfa5bf4edec972aaeeefc20a87d9341"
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
