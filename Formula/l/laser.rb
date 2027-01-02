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
    manifest_sha256 "6b148c3ea14b4edaffc1334c635e7d6c4c5b7236cdde15ef22150875c75010ee"
    sha256 arm64_tahoe:   "ccaf1401b1c1054845d6e6f65cdb408bd8b0f4cb828192e09aff9ec5a57f5725"
    sha256 arm64_sequoia: "a94b58a41bc429d6345564af6ee8009551a834db70265b1a3fd8a3634e2b709a"
    sha256 arm64_linux:   "ade02060386de941f5401bd38f6de0a7e261d0477910119cbbbd6c3530ad63eb"
    sha256 x86_64_linux:  "84451ff9dc832802eeef8865e54f605c5b2633bac2f6150b3b9156638b15d57c"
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
