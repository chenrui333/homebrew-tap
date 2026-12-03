class Fnc < Formula
  desc "Interactive text-based user interface for Fossil"
  homepage "https://fnc.sh/"
  url "https://fnc.sh/uv/dl/fnc-0.18.tar.gz"
  sha256 "49f94c67e00213440d84f3b09bcf75850f9b6e8d8721856d68f4596c49cec780"
  license "ISC"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b0764f24ca9a68e6db807cab46bdf34c4024733ce0867c8b6dcc82396f052bb4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "55510c56653c398274bec0dc6d65521200ced1789c3e68eb840eb81af83b8801"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "800fcd06afe9cfedd63d1a1a5c00562c52649dc91180c2cedd0c1e8dcbc3d8c0"
    sha256 cellar: :any,                 arm64_linux:   "b3a13bcff50822042cf9ae07bfa2dbb5b499f5a4e141a8dfd0b5b92c2f940c93"
    sha256 cellar: :any,                 x86_64_linux:  "d14e6818455ee64663607665e6d17ed2140045a2c880a7e72b1b5cd8bc53416d"
  end

  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    require "open3"

    output, status = Open3.capture2e(bin/"fnc", "--version")
    if status.success?
      assert_match version.to_s, output
    else
      assert_match "stdin is not a tty", output
    end

    output = shell_output("#{bin}/fnc 2>&1", 1)
    assert_match(/stdin is not a tty|no work tree or repository found/, output)
  end
end
