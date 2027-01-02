class Laser < Formula
  desc "Readable ls alternative with colors, Git status and Lua filters"
  homepage "https://github.com/jmattaa/laser"
  # v1.7.9 was re-tagged upstream (only the `update-homebrew.yml` workflow changed); pin the tag commit
  url "https://github.com/jmattaa/laser.git",
      tag:      "v1.7.9",
      revision: "ad3f9fb71fe3675ce7fde3a9c96447f158bc323c"
  license "MIT"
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

    # libgit2 reads the status.
    system "git", "init", "--quiet", "files"
    output = shell_output("#{bin}/lsr --no-lua --git-status=files files")
    assert_match(/small\.txt\S* \[a\]/, output)
  end
end
