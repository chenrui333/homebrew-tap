class Xcpkg < Formula
  desc "Package builder for Xcode projects in C, C++, Rust, Zig, Go, Haskell, etc"
  homepage "https://github.com/leleliu008/xcpkg"
  url "https://github.com/leleliu008/xcpkg/archive/8599dc091052448d016831055bd96d958120772f.tar.gz"
  version "0.30.0"
  sha256 "69ed7002aa49d9ece103c54f7483ab010bf33aceb5e6a98ab32728b2cbd87434"
  license "Apache-2.0"
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "53604a832cee804ec2226e034d3f020e803c960969a81f6884c54ec7839aa175"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6477eca58a7111e91e29a420021bcaede64844bf19939fc20d72abae07713265"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "15f9ffb4f10ae6cbc49d43d3318b27fe678f6e8842281e3a128d1ba7e4dd4616"
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkg-config" => :build

  depends_on "curl"
  depends_on "jansson"
  depends_on "libarchive"
  depends_on "libgit2@1.9"
  depends_on "libyaml"
  depends_on :macos
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "cmake", "-S", "c", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xcpkg --version")
    assert_match(/^xcpkg\.build\.openssl: 4\./, shell_output("#{bin}/xcpkg about"))
    assert_match "sysinfo.ncpu", shell_output("#{bin}/xcpkg sysinfo")

    system "git", "init", "--quiet", "--initial-branch=master", "repo"
    (testpath/"repo/hops.yml").write "summary: hops\n"
    system "git", "-C", "repo", "add", "hops.yml"
    system "git", "-C", "repo", "commit", "--quiet", "--message", "hops"
    system bin/"xcpkg", "formula-repo-add", "brew", "file://#{testpath}/repo"
    assert_equal "summary: hops\n", (testpath/".xcpkg/repos.d/brew/hops.yml").read
  end
end
