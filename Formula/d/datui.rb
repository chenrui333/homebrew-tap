class Datui < Formula
  desc "Data exploration in the terminal"
  homepage "https://derekwisong.github.io/datui/"
  url "https://github.com/derekwisong/datui/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "b8bcfafd585fe6f2c803ad0454788a0bd13100be1548c1512a4c8659e78c2fad"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "64773aca04aeca53f0f2948b74e778914eb71eb0a5da3d04161bbad274d6b07c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e8bc0309e05d8e81bfc80c68eba460b16d910bfa9319cf429473315d9a72f526"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "61e19b79d6c3b4c94bbc42d76dd0453e5128cf529d10cf36da19fc92c669c151"
    sha256 cellar: :any,                 arm64_linux:   "2e4c892cbac01b445ff0ba15e855c4fe4b76c02392cd0dd5ce599887dd9066d5"
    sha256 cellar: :any,                 x86_64_linux:  "4be80514ad8421785fa8b029a66c268220a99da6ba5fea6a41b2c15ab27655ea"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "fontconfig"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--bin", "datui", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/datui --version")

    output = shell_output("HOME=#{testpath} #{bin}/datui config init")
    assert_match(/Wrote .*config\.toml/, output)
  end
end
