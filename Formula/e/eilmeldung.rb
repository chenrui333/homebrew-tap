class Eilmeldung < Formula
  desc "Feature-rich TUI RSS reader"
  homepage "https://github.com/christo-auer/eilmeldung"
  url "https://github.com/christo-auer/eilmeldung/archive/refs/tags/2.0.0.tar.gz"
  sha256 "6cfef7f89dd35c081d0c8ca2989874d119774e7b0dce79859c0bde478bf6a5f7"
  license "GPL-3.0-or-later"
  head "https://github.com/christo-auer/eilmeldung.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a319ade3dc1979ae41605b215b8d9739a69c7ac63ddcf9ea03d1dcf699996735"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "88ecac9e2d5e846bb6d440088c07a9542feeb005fd9a23d8c76f5bc6010b9b78"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d09028031af9aa6a26ef659afae635a8fcf6be2da08cf8683d8c2b671e164a6b"
    sha256 cellar: :any,                 arm64_linux:   "40fa3f6a083eaf6dfd6fff9230f44f673b1921e08aaf6fbc39ca1505709af218"
    sha256 cellar: :any,                 x86_64_linux:  "168621cf05751cf4f24fd7d1728de51972e477484473a9f139977eb8631b1d64"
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
