class Eilmeldung < Formula
  desc "Feature-rich TUI RSS reader"
  homepage "https://github.com/christo-auer/eilmeldung"
  url "https://github.com/christo-auer/eilmeldung/archive/refs/tags/2.0.1.tar.gz"
  sha256 "7adee87b79a861a310e2ad817c4240c48923fd4fd1f5816b8b5b2b7a28632cd6"
  license "GPL-3.0-or-later"
  head "https://github.com/christo-auer/eilmeldung.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c47f77ebc3e7f5535a21f1c6e4323558f9cf1963185bf4da00c4353337edaa26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f786bd45031936c3665c418bbfcce3abe1e84b17d2c49a00f2e090b6d45f012e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7bd5c26df43bcf2a2c072c2bdffd5b5d836f0476e80241b1ba82f3e54f451650"
    sha256 cellar: :any,                 arm64_linux:   "fdfd3ce5b95cf841980ba260bec3aae060c2c9fb1574f54dc48cace505bd3db9"
    sha256 cellar: :any,                 x86_64_linux:  "c332b51304a179e5cff323e60dcb377bc2f1694483082dabd53ca057f830e7f7"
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
