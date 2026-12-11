class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.17.0.tar.gz"
  sha256 "ced96e763ba83bf4c47f076a00fa9a26eceb9b87c15f121ca936b7771120a6cb"
  license "GPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "cfec85dc21127c11e6b626f7a3231e14b1e63105cdcd9ee8943af28e47321962"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0fd392eec588730e82a2c7c499112b780369286e5f50a92bd35741c4b6d3ac09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8aee7841939453b612e71460b17db01dd8364deb72ca8e6737fe1392720904e4"
    sha256 cellar: :any,                 arm64_linux:   "f8582c8a649bc3858a88a0b1eb43614ce9abe9f5160640f254dcd006225f4248"
    sha256 cellar: :any,                 x86_64_linux:  "15bd6f1c2be99812f3f7a5122c8487612d26f0e724f70b98801e281726ab28b0"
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
