class CapsLog < Formula
  desc "Terminal journaling tool with a calendar view of daily logs"
  homepage "https://github.com/nikoladucak/caps-log"
  url "https://github.com/nikoladucak/caps-log/archive/refs/tags/1.2.1.tar.gz"
  sha256 "10090ffc24ae28b7c466999d47c46c649daacbac86107d909d78bafef0e012d7"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "03f1b3267b77cee15251e6ec090f6f94f885b3670de435b7600a8559f130ac81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a13b3db4ed786ca31bbb4c82f7b80454061c4f93be48c032fcb3b6ec7fa895c4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "04adc77c139439cde1402c6d28a6e8c508d727332c0ab35e38c7584679e3fd34"
    sha256 cellar: :any,                 arm64_linux:   "4e6fe4cd7d44388d58628e0e62d3a2785c1409e920200af58d1652acc0de0d1c"
    sha256 cellar: :any,                 x86_64_linux:  "130da4e522f871e8cda3c92fa90d1a9dc2893a10d54fe22b0677493006c62090"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "fmt"
  depends_on "libgit2"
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
  end
end
