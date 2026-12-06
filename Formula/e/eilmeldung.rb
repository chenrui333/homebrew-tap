class Eilmeldung < Formula
  desc "Feature-rich TUI RSS reader"
  homepage "https://github.com/christo-auer/eilmeldung"
  url "https://github.com/christo-auer/eilmeldung/archive/refs/tags/1.10.1.tar.gz"
  sha256 "aa62a74eabb7f8cecf38faac1485ea6a712dc4b618d97c92ef8571703d74f0ee"
  license "GPL-3.0-or-later"
  revision 1
  head "https://github.com/christo-auer/eilmeldung.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4a4df99dfa9a50773a95a59523c5e776f5d3cf6d4331783d36500179f8ccdf5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "35422386ce1cb5d7d84aeb5a9a4e7e3d849e60767dbe0b4122af0b63573dcddd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7515e1b6e39c4380b09a001d20da10249e0bdbb88848e341fe342f861e8cf82d"
    sha256 cellar: :any,                 arm64_linux:   "1bf42c18648df5e0b64641b6407a258f7a2852d2a7ba10cad7d7a5c5ac43cdfd"
    sha256 cellar: :any,                 x86_64_linux:  "780438fedced97b5c3d6653634e1fe60f0808505dd0691c9e3376fb4d642588f"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libxml2"
  depends_on "sqlite"

  on_linux do
    depends_on "llvm" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "timeout"

    assert_match version.to_s, shell_output("#{bin}/eilmeldung --version")

    output = +""
    PTY.spawn({ "HOME" => testpath.to_s, "TERM" => "xterm-256color", "XDG_CONFIG_HOME" => testpath.to_s },
              (bin/"eilmeldung").to_s) do |r, w, _pid|
      Timeout.timeout(15) do
        loop do
          output << r.readpartial(1024)
          next if output.exclude?("Welcome") || output.exclude?("Provider")

          w.write("\u0003")
          break
        end

        loop { output << r.readpartial(1024) }
      rescue EOFError, Errno::EIO
        nil
      end
    end

    assert_match "Welcome", output
    assert_match "Provider", output
  end
end
