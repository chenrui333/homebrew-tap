class Laser < Formula
  desc "Readable ls alternative with colors, Git status and Lua filters"
  homepage "https://github.com/jmattaa/laser"
  url "https://github.com/jmattaa/laser/archive/refs/tags/v1.7.8.tar.gz"
  sha256 "4166d9da88d274777e10ae9da81a9c58ad99d74a03c19bb54add1913b7db32c1"
  license "MIT"
  revision 1
  head "https://github.com/jmattaa/laser.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "36e434fcb1e887c30fcbb2782ed490fa1b2bcdae5e72c1cdb735f402aff0f13b"
    sha256 arm64_tahoe:   "8d40e6419c81dd3ed38f6772368c9b1f653cf55bafcf82af9bf3973f7e7e02c4"
    sha256 arm64_sequoia: "7486abaf4dfad242f77dade0e8e63395d7d18d4aaf3c6b116d8c9ae92de0f321"
    sha256 arm64_linux:   "1c2391d4bf01b8ef46ddcbab5506ca6c7f3c89d5f6842390f6716591f983c393"
    sha256 x86_64_linux:  "368df49ef04a8f0a72ca83dc065e6125955a124a36ca953ac4fa75ab3b843004"
  end

  depends_on "cmake" => :build
  depends_on "libgit2@1.9"
  depends_on "lua"

  conflicts_with "lsr", because: "both install `lsr` binaries"

  deny_network_access!

  def install
    # `realpath` needs a buffer of PATH_MAX bytes. That is 4096 on Linux, so `--git-status` aborts there.
    # TODO: Remove when upstream uses PATH_MAX: https://github.com/jmattaa/laser/blob/main/include/laser.h
    inreplace "include/laser.h", "#define LASER_PATH_MAX 1024", <<~C.chomp
      #include <limits.h>
      #define LASER_PATH_MAX PATH_MAX
    C

    # Upstream copies its default Lua scripts to `~/.lsr` during the build.
    system "cmake", "-S", ".", "-B", "build", "-DLUA_SCRIPTS_INSTALL_PATH=#{pkgshare}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    generate_completions_from_executable(bin/"lsr", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lsr --version")

    (testpath/"files/small.txt").write "brew"
    (testpath/"files/large.txt").write "a" * (2 * 1024 * 1024)
    output = shell_output("#{bin}/lsr --no-lua --filter=large files")
    assert_match "large.txt", output
    refute_match "small.txt", output

    system "git", "init", "--quiet", "files"
    output = shell_output("#{bin}/lsr --no-lua --git-status=files files")
    assert_match(/small\.txt\S* \[a\]/, output)
  end
end
