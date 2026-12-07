class LibX < Formula
  desc "Browse your calibre library from the terminal"
  homepage "https://github.com/Benexl/lib-x"
  url "https://github.com/Benexl/lib-x/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "f9c3464a207f3dca3192491c9d23bb63c72c03d136d8e5dd426906689b7d47f7"
  license "GPL-3.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, all: "f99528ccd0f1c6500e9abd0e7ffb8459a07d85b50855e06e35235c8367745dec"
  end

  deny_network_access!

  def install
    bin.install "lib-x"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lib-x --version")

    # Accept Rofi with gum or the built-in prompt's default.
    output = pipe_output("#{bin}/lib-x --generate-desktop-entry", "y\n", 0)
    assert_match "Exec=#{bin}/lib-x --launcher rofi --no-disown-reading-process", output
    assert_path_exists testpath/".config/lib-x/config"
  end
end
