class CapsLog < Formula
  desc "Terminal journaling tool with a calendar view of daily logs"
  homepage "https://github.com/nikoladucak/caps-log"
  url "https://github.com/nikoladucak/caps-log/archive/refs/tags/1.2.1.tar.gz"
  sha256 "10090ffc24ae28b7c466999d47c46c649daacbac86107d909d78bafef0e012d7"
  license "MIT"
  revision 2

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "01e3228419c2a2c1b3e4dd08781b899fc6a882e5202f2fe43616015aa105c453"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "61799c0b0dbfa338264c8f4ff368751047310628843d0cfb7565304180991da6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "73cfaf760e0dbd3343824724112238110dc106cb3e91d4a8aeb28e48f42deda5"
    sha256 cellar: :any,                 arm64_linux:   "939977c1b077e3924ad2ec49c0f29321fb5e4517e348aa5502efc61940e0a1d6"
    sha256 cellar: :any,                 x86_64_linux:  "4053243e7fc79424bb4b9829139aa83ab45abd765efa93ef4e4c76226c820943"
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
