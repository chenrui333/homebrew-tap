class ImgcatGo < Formula
  desc "Display images and GIFs in the terminal"
  homepage "https://github.com/danielgatis/imgcat"
  url "https://github.com/danielgatis/imgcat/archive/refs/tags/v1.0.23.tar.gz"
  sha256 "027a5f673b92fa85e993efa48be260c5cc5cb42f421f611741b279b46f1dfb25"
  license "MIT"
  head "https://github.com/danielgatis/imgcat.git", branch: "master"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Installed as `imgcat-go` because the unrelated `imgcat` formula owns `imgcat`.
    system "go", "build", *std_go_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    # 2x2 bitmap with a red row above a blue row.
    header = ["BM", 70, 0, 54].pack("a2VVV") + [40, 2, 2, 1, 24, 0, 16, 0, 0, 0, 0].pack("VVVvvV6")
    blue = [255, 0, 0, 255, 0, 0, 0, 0].pack("C*")
    red = [0, 0, 255, 0, 0, 255, 0, 0].pack("C*")
    (testpath/"image.bmp").binwrite(header + blue + red)
    output = shell_output("#{bin}/imgcat-go -cols 2 -rows 2 image.bmp")
    assert_match "\e[48;2;255;0;0m\e[38;2;0;0;255m", output

    (testpath/"notes.txt").write "not an image"
    assert_match "invalid MIME type: text/plain", shell_output("#{bin}/imgcat-go notes.txt 2>&1", 1)
  end
end
