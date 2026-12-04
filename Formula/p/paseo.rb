class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.19.0.tgz"
  sha256 "17702e2707d0be98160e3f9e1e39b770f1ba310ded8aa1400c52d1e4293e5884"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c1b40baf78c68c55e45d7db5f62f5191cd038b50ec759f52a746cdd600afae93"
    sha256               arm64_tahoe:   "6983e5f228d1091ecccfcfaf9fa6e90ddd6f22046e5992ba0ce3b8a60e23d8a1"
    sha256               arm64_sequoia: "d70e3e7bcdb551f705f2a581c41f1cdc8b9958b1a2f5994a230b8375a2b5903c"
    sha256 cellar: :any, arm64_linux:   "5e1c941223adb4ac47b3f500c0c30b886dfdaee7f14461bc217c83f3b999367e"
    sha256 cellar: :any, x86_64_linux:  "226dcaf671c25ae7f7d36c56c8568ac92257a4c064af46a80d7a6be747af6bf1"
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
