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

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0bec614c0c458ae02b9100d4147accfbebc60eb0b0a5d3ce87ea5219f09da434"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ebd7a2c10f5f7f3d55c18e09f4992070949ac760dd7a1f0390dc60b9efda2b18"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5f28a39335d50d31e7a8ae992fdce5ebbf2adc3b5da6f8f1321cf422608777fc"
    sha256 cellar: :any,                 arm64_linux:   "8ebb84837525d34940ec0b1085945da3c641945cdc6f4b438e01cfceced5ddd1"
    sha256 cellar: :any,                 x86_64_linux:  "ff8528d9ab9608813fd2132169650ec799b4fd73f1287889f93bfe6b466a8799"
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
