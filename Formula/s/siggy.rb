class Siggy < Formula
  desc "Terminal-based Signal messenger client with vim keybindings"
  homepage "https://github.com/johnsideserf/siggy"
  url "https://github.com/johnsideserf/siggy/archive/refs/tags/v1.22.1.tar.gz"
  sha256 "e89f47f0e437c28316fffef6b934704029733323a85a35975476198f1f8bc257"
  license "AGPL-3.0-only"
  head "https://github.com/johnsideserf/siggy.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b2c6d16477566e5dacba666771c1df1f84d510c82bcd1af1e2908d5090390e72"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8b6049a6cb07b46cd798c0518157582cee97b01d2f928f56ba2528b62dbacee3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1f3dce93157c35e23db6541a85b1bffb50b1b8ffcac23f9e6f32d7f95a2e6ef1"
    sha256 cellar: :any,                 arm64_linux:   "163981678ea2e28bf3309b2ff36e871a2fdf8ef456278b1a33095b5565b4e5bf"
    sha256 cellar: :any,                 x86_64_linux:  "df042790ecc18837e2cb6620390307bf6efa23b0cf8fc653e097a7b5cff1b5b0"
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
