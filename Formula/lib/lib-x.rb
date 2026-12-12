class LibX < Formula
  desc "Browse your calibre library from the terminal"
  homepage "https://github.com/Benexl/lib-x"
  url "https://github.com/Benexl/lib-x/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "f9c3464a207f3dca3192491c9d23bb63c72c03d136d8e5dd426906689b7d47f7"
  license "GPL-3.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "675d97da3dc8878ebf97ea98a4a8cbe180007af4ec108a1a394b902100951c43"
    sha256 cellar: :any_skip_relocation, all: "55ce11ad21a82fdd8f098391ceb4e014a50e7e81ed0f900f58ce90e7dec41f98"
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
