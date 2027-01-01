class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.21.1.tar.gz"
  sha256 "a8072240addfd8a38538b7b69a59faa04bcbd26a333a2d71e6c8e38eef27657f"
  license "AGPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d5ac05b5f5478e225bca18d19effb7429e0fe0d51ba176a63e35857f49a9b2bf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2888812dd654c6a8787778c42bdfd9becfb29c83ab1276a98edad39fbf03ea26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "dc539e6e530207e4e8b4ce5e206cdeebee36ab9a5c6906da7cf38402ad4c593d"
    sha256 cellar: :any,                 arm64_linux:   "02bd9d7393406019afe281bffdaa2a090a2ea325ccc0796c179671074d3760b0"
    sha256 cellar: :any,                 x86_64_linux:  "c2a506a47bfa8b12d2b093443c4e34c29bc6ccac1a0267255f68130ae03bb00c"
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
