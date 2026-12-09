class Cashd < Formula
  desc "TUI for personal finance management"
  homepage "https://github.com/hzqtc/cashd"
  url "https://github.com/hzqtc/cashd/archive/refs/tags/0.3.0.tar.gz"
  sha256 "b077dfdbfe362acbe5aca657b3875fc5d76bdd5bfa383db91a91c45207160796"
  license "MIT"
  head "https://github.com/hzqtc/cashd.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "84bdb185a303036a5106b36f01ed448b2fb473e2c4b0e49017aa750e7bb61989"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "466493bdb49bc13b941837482721de86900caa25b6361291dfe684679b6a1049"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "466493bdb49bc13b941837482721de86900caa25b6361291dfe684679b6a1049"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "19c87973561082c6014e29436975f26aea9634f89cd70d4fde234d700d0584b4"
    sha256 cellar: :any,                 x86_64_linux:  "591c0f9cfde7c47929ff9af5740a4c377d5c7566f2cd2d828e1cb4d659f3088b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The 0.2.0 release embeds an outdated version file.
    (buildpath/".version").atomic_write "#{version}\n" unless build.head?
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cashd --version")
  end
end
