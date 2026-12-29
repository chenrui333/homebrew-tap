class Nanobrew < Formula
  desc "Fast package manager for macOS and Linux"
  homepage "https://nanobrew.trilok.ai"
  url "https://github.com/justrach/nanobrew/archive/refs/tags/v0.1.216.tar.gz"
  sha256 "867b2b3a0ec68367314b5f7e2ef088f82126b3203a4b364e9bb50781c7ebcf79"
  license "Apache-2.0"
  head "https://github.com/justrach/nanobrew.git", branch: "main"

  # Upstream also tags dependency builds such as `intel-libraries-45799733378-1`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "258ada330aed2b1a3b70472c9896f24edfffef03d0afb2bae29d18b893244981"
    sha256 arm64_tahoe:   "6a06b9b481ccf333d36c32dbd4a83d9a3f0ba113b71bea37e6ebf506e200b9ca"
    sha256 arm64_sequoia: "907c06f4aba69817348df8edf65014cfe914c64c08662f6f25e74a13acfbdd35"
    sha256 arm64_linux:   "4879034e13b83e71ed387b3370ae404b4a21e2f703d0a8512715328885572e2c"
    sha256 x86_64_linux:  "5b7bf2337be89492a4c0168fad3dc1c71ea4c20156a4ebf065564b1d9428f582"
  end

  # TODO: Use the latest Zig once upstream supports it. Zig 0.17 rejects the `**` operator in this source.
  depends_on "zig@0.16" => :build

  conflicts_with "nb", because: "both install `nb` binaries"

  deny_network_access!

  def install
    zig = formula_opt_bin("zig@0.16")/"zig"
    system zig, "build", *std_zig_args
    generate_completions_from_executable(bin/"nb", "completions")
  end

  def caveats
    <<~EOS
      Run `sudo nb init` before installing packages with nanobrew.
    EOS
  end

  test do
    output = shell_output("#{bin}/nb help")
    assert_match "nanobrew", output
    assert_match version.to_s, output
    assert_match "nb <command> [arguments]", output

    assert_match "unknown command 'not-a-real-command'", shell_output("#{bin}/nb not-a-real-command 2>&1", 1)
  end
end
