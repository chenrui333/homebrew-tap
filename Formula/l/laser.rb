class Laser < Formula
  desc "Readable ls alternative with colors, Git status and Lua filters"
  homepage "https://github.com/jmattaa/laser"
  url "https://github.com/jmattaa/laser/archive/refs/tags/v1.7.8.tar.gz"
  sha256 "4166d9da88d274777e10ae9da81a9c58ad99d74a03c19bb54add1913b7db32c1"
  license "MIT"
  head "https://github.com/jmattaa/laser.git", branch: "main"

  depends_on "cmake" => :build
  depends_on "libgit2"
  depends_on "lua"

  conflicts_with "lsr", because: "both install `lsr` binaries"

  deny_network_access!

  def install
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
  end
end
