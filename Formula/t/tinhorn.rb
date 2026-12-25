class Tinhorn < Formula
  desc "Terminal dice roller with physically simulated 3D dice"
  homepage "https://github.com/puradox/tinhorn"
  url "https://github.com/puradox/tinhorn/archive/refs/tags/v0.2.2.tar.gz"
  sha256 "c36f75dadccdcdc5c3895e6b7bf80d23bbe28efb22071df92f9b96ca225d1b36"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/puradox/tinhorn.git", branch: "main"

  # Library releases use separate `tinhorn-core-v*` tags.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/tinhorn")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tinhorn --version")

    command = "#{bin}/tinhorn --json --seed 42 2d20kh1+3"
    roll = JSON.parse(shell_output(command))
    dice = roll.fetch("terms").first.fetch("dice")
    assert_equal 2, dice.length
    assert_equal dice.map { |die| die.fetch("value") }.max + 3, roll.fetch("total")
    assert_equal roll, JSON.parse(shell_output(command))

    output = shell_output("#{bin}/tinhorn --print 3x6 2>&1", 2)
    assert_match "unexpected character 'x'", output
  end
end
