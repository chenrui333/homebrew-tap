class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.19.1.tgz"
  sha256 "a6cae4f9db8e7bf5545e2aed93e6a1f146efba23c9741f8f50c167d5e23795c4"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1db5f93b467a9a5afc94d9e7cb0d70b1c637cfcf9df20efb97f0194ab9d267c5"
    sha256               arm64_tahoe:   "d44e0d4c9d8a8fa4db29fc9f8658f87c5a6e2e339d8f4b582e0fe815c69f793f"
    sha256               arm64_sequoia: "d44e0d4c9d8a8fa4db29fc9f8658f87c5a6e2e339d8f4b582e0fe815c69f793f"
    sha256 cellar: :any, arm64_linux:   "63974c82ccd7ca7ccd7fe82552eaa1e7ca0d2eb28eb2d4f6798ad7a66bcf35f5"
    sha256 cellar: :any, x86_64_linux:  "c51e4940e5739ccf2a53d57c5861536b612575f342b3652098099eae03647687"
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
