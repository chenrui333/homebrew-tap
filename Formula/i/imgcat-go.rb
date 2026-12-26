class ImgcatGo < Formula
  desc "Display images and GIFs in the terminal"
  homepage "https://github.com/danielgatis/imgcat"
  url "https://github.com/danielgatis/imgcat/archive/refs/tags/v1.0.23.tar.gz"
  sha256 "027a5f673b92fa85e993efa48be260c5cc5cb42f421f611741b279b46f1dfb25"
  license "MIT"
  head "https://github.com/danielgatis/imgcat.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f0506ac172f895dbb47ad55a933fc8ea83798ef1268fe83b45145d83404dfbb0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "abb3918bb4487a0aa5b87698613243d25b927466c659acd4c522c3b63d7027a7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "abb3918bb4487a0aa5b87698613243d25b927466c659acd4c522c3b63d7027a7"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "339329fb3b8b5644c0e403a777400b44dbdc5475e9caf5acc18d17f6cc8606dd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3ebf1c3d58f3b6aea774657453549524901ad7627fcc1c426849e25ab48b6aed"
  end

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
