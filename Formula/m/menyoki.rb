class Menyoki < Formula
  desc "Take screenshots and screencasts and process images"
  homepage "https://menyoki.cli.rs"
  url "https://github.com/orhun/menyoki/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "f1a57124965ffb14fda985fa6dfb430538bbad83347f09ca2a207756a0687996"
  license "GPL-3.0-only"
  head "https://github.com/orhun/menyoki.git", branch: "master"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "libx11"
    depends_on "libxrandr"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    man1.install "man/menyoki.1"
    man5.install "man/menyoki.conf.5"
    bash_completion.install "completions/menyoki.bash" => "menyoki"
    fish_completion.install "completions/menyoki.fish"
    zsh_completion.install "completions/menyoki.zsh" => "_menyoki"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/menyoki --version")

    (testpath/"in.ppm").write <<~EOS
      P3
      2 2
      255
      255 0 0  0 255 0
      0 0 255  255 255 255
    EOS
    system bin/"menyoki", "edit", "in.ppm", "--convert", "--resize", "4x3", "png", "save", "out.png"
    system bin/"menyoki", "analyze", "out.png", "save", "report.txt"
    report = (testpath/"report.txt").read
    assert_match(/Format:\s+PNG/, report)
    assert_match "Dimensions: 4x3px", report
  end
end
