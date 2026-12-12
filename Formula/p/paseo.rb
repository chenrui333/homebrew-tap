class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.21.1.tgz"
  sha256 "455daadd0da3ce0963e2e7863c72fc8f9686fc103ced0b790239f52320656d4f"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e67d86f7bd3e5b1d4c4883daf4d8441c0b54c81826eb7e7a537fa5947e2f3f92"
    sha256               arm64_tahoe:   "da5af7d96ab6b715934c29f58ca8d19fa424811f68b74a5ab0fd3a321c12666c"
    sha256               arm64_sequoia: "da5af7d96ab6b715934c29f58ca8d19fa424811f68b74a5ab0fd3a321c12666c"
    sha256 cellar: :any, arm64_linux:   "4dc1d68a5e5a306056fa80e832566ac383761e9988cb3c4035e200d029239890"
    sha256 cellar: :any, x86_64_linux:  "8a16c01d56f4b098171335592b44a7166b3d08c77ff026c7ac911400a4f2e350"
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
