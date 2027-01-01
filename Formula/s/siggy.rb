class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.21.1.tar.gz"
  sha256 "a8072240addfd8a38538b7b69a59faa04bcbd26a333a2d71e6c8e38eef27657f"
  license "AGPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "31c76a08ebfaba3672926098dbdf1af4a83dbe419dfb94acb7771864b94d7fac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7a8468563d00c2f7cecda2d444e0ff8af7a86c35f121fa50825dce4428e74367"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f014951e7a86f7e964200e9f63a45e79ea3e425102bf1525e7135aaef7a53426"
    sha256 cellar: :any,                 arm64_linux:   "232426b9eed5541625b7cd15647dc170a0a0afc2f2060b1783ba6550a923e77b"
    sha256 cellar: :any,                 x86_64_linux:  "f0d2ef1008212f1aa03495207316bc6925baae4822d51d4a10163ffe56ac7cb5"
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
