class Xled < Formula
  desc "Transform tabular data using regular expressions"
  homepage "https://github.com/excelano/xled"
  url "https://github.com/excelano/xled/archive/refs/tags/v0.13.3.tar.gz"
  sha256 "e31a0be6c6bb2d0527058ecb52cbeda085bc1a6d8157e6c256dafcdcf4dca122"
  license "MIT"
  head "https://github.com/excelano/xled.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c07dbb024c5c21ef9dcab616260f75cc8e382d0702ffe5e9fe4e24825fcfef62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b8a477734f62f0fa689eecd70dcb522611cbb3a7f8ab850cbb68c1130df8ec29"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8c6c5b38e4d67dbee6516dccd6caa00993489f83c578ad912f757a0cb1ce9ec0"
    sha256 cellar: :any,                 arm64_linux:   "93b8d926ffbbb90c04a7ddac2df1b5f51ec53450e4d20d0dc335c18bc091b6b3"
    sha256 cellar: :any,                 x86_64_linux:  "6091bfdd8772115f40843fac7e5f7019a07a0b61f7e1ef2ebd65f3c4f382fad5"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xled --version")
    (testpath/"input.csv").write("name\nold\n")
    assert_equal "name\nnew\n", shell_output("#{bin}/xled '[name] s/old/new/' #{testpath}/input.csv")
  end
end
