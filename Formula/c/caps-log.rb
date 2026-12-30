class CapsLog < Formula
  desc "Terminal journaling tool with a calendar view of daily logs"
  homepage "https://github.com/nikoladucak/caps-log"
  url "https://github.com/nikoladucak/caps-log/archive/refs/tags/1.2.1.tar.gz"
  sha256 "10090ffc24ae28b7c466999d47c46c649daacbac86107d909d78bafef0e012d7"
  license "MIT"
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ba3bcfda822e7870ae4d36cd3890b08529a3dab384bde998275d8735c36ce0c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c304aeb8e7b1b8779a1945a4ccf5d886a1dd4a4f7dea1e912db104874a3c564b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "627a0ecf4ccbf5b32766be17f4c34f07dc72909a1511d7f8f0f8d47be8e3764d"
    sha256 cellar: :any,                 arm64_linux:   "1a69761576e289b9240bb9bd8bc59a8f96e48923e53d63a04ad137f1123c904a"
    sha256 cellar: :any,                 x86_64_linux:  "41fc63da5f55d3493df02a6d774b37f555516f78ea9e31c57e633b779962907d"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "fmt"
  depends_on "libgit2@1.9"
  depends_on "openssl@4"

  # The release is written for the FTXUI 5 API, which is older than the `ftxui` formula.
  resource "ftxui" do
    url "https://github.com/ArthurSonzogni/FTXUI/archive/refs/tags/v5.0.0.tar.gz"
    sha256 "a2991cb222c944aee14397965d9f6b050245da849d8c5da7c72d112de2786b5b"
  end

  deny_network_access!

  def install
    inreplace "CMakeLists.txt", "set(OPENSSL_USE_STATIC_LIBS TRUE)\n", ""
    # The options are declared without dashes, so `--encrypt` and `--decrypt` are ignored and the TUI starts.
    # TODO: Remove in the next release, which rewrites this code:
    # https://github.com/nikoladucak/caps-log/commit/a4eeed57d
    inreplace "source/main.cpp" do |s|
      s.gsub! 'cliOpts.count("--encrypt")', 'cliOpts.count("encrypt")'
      s.gsub! 'cliOpts.count("--decrypt")', 'cliOpts.count("decrypt")'
    end

    # Current fmt no longer declares `fmt::format` in `fmt/core.h`.
    inreplace "source/view/annual_view.cpp", '#include "fmt/core.h"', "#include <fmt/format.h>"

    resource("ftxui").stage buildpath/"ftxui"
    args = %W[
      -DCAPS_LOG_VERSION=#{version}
      -DFETCHCONTENT_SOURCE_DIR_FTXUI=#{buildpath}/ftxui
      -DHOMEBREW_ALLOW_FETCHCONTENT=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    doc.install "ftxui/LICENSE" => "LICENSE.ftxui"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/caps-log --help")

    entry = testpath/"logs/y2026/d2026_01_02.md"
    entry.write "# Title\n\n# Brewing\n* pilsner\n"
    args = ["--log-dir-path", testpath/"logs", "--password", "hops"]
    system bin/"caps-log", "--encrypt", *args
    refute_match "pilsner", entry.binread
    system bin/"caps-log", "--decrypt", *args
    assert_match "* pilsner", entry.read

    touch ["id_brew", "id_brew.pub"]
    (testpath/"config.ini").write <<~INI
      log-dir-path=#{testpath}/logs

      [git]
      enable-git-log-repo=true
      repo-root=#{testpath}/logs
      ssh-key-path=#{testpath}/id_brew
      ssh-pub-key-path=#{testpath}/id_brew.pub
      main-branch-name=main
      remote-name=origin
    INI
    assert_match "could not find repository", shell_output("#{bin}/caps-log --config config.ini 2>&1", 1)
  end
end
