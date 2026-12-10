class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.20.3.tgz"
  sha256 "fd68d5872a72a9443a12d9fba29f2aa3b08034ff33d35f233739b33f4ff817e0"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b48ed217b45d419dbacc738631c24a91a5ec6cd4418439a7696c5629a885f613"
    sha256               arm64_tahoe:   "17e41d98050ff4664121cb6d4612a848d986720151e0b338b5fdfef301ce834e"
    sha256               arm64_sequoia: "17e41d98050ff4664121cb6d4612a848d986720151e0b338b5fdfef301ce834e"
    sha256 cellar: :any, arm64_linux:   "7e90b4328e71e7e6ab027e65a93032f07b37420fdaebe5923c0bd3996b63a417"
    sha256 cellar: :any, x86_64_linux:  "74051107efc848832a3364e71e3bd475e412bbb3d7e7852463887fe0bf4426cc"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args

    # Keep only the native node-pty prebuild to avoid shipping non-native binaries.
    node_pty_prebuilds = libexec/"lib/node_modules/@getpaseo/cli/node_modules/node-pty/prebuilds"
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    native_prebuild = "#{os}-#{arch}"
    node_pty_prebuilds.children.each do |prebuild|
      rm_r prebuild if prebuild.basename.to_s != native_prebuild
    end

    # Homebrew Linux uses glibc; the optional musl binaries reference libc.so.
    if OS.linux?
      libexec.glob("lib/node_modules/@getpaseo/cli/node_modules/@msgpackr-extract/*/*.musl.node").each do |file|
        rm file
      end
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/paseo --version")
    output = shell_output("#{bin}/paseo --not-a-real-option 2>&1", 1)
    assert_match "not-a-real-option", output
  end
end
