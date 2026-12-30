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
    manifest_sha256 "9e57dcac7b22df4c20d2e0eaa8c1dec2b7ad8151e9b4152dc36c467dc939bd4a"
    sha256 arm64_tahoe:   "698d04f16db3730bba3818c6b73d5351ca736e4195fa41dce9c9a7100d99c555"
    sha256 arm64_sequoia: "ba68c261a62ab91dd6bb102511ec6941d5807cc8cddb50d75e582fcdbc25986e"
    sha256 arm64_linux:   "993cdcd51f28f680093a6209b81b4b4643245ee5d3453dbb6ecb2a83a25d36da"
    sha256 x86_64_linux:  "e54fd556300050b360e59c44f93c2fb14877ccb3d80107e1f8f366fd496e0a3b"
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
