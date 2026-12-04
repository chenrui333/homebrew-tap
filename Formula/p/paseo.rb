class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.19.1.tgz"
  sha256 "a6cae4f9db8e7bf5545e2aed93e6a1f146efba23c9741f8f50c167d5e23795c4"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c22fa8a232b67f48ba5cc4131498b62b6332f0c7d47bc6b9b183756e698e0eb4"
    sha256               arm64_tahoe:   "f72048e42615a6adc7767f9aeeddc172b9b344533c2081568a26e86a28615ca0"
    sha256               arm64_sequoia: "f72048e42615a6adc7767f9aeeddc172b9b344533c2081568a26e86a28615ca0"
    sha256 cellar: :any, arm64_linux:   "5cf704f3970e10b12fabfd8bad1e57d1be479ad7fc2246ed1909b6af19d76eb1"
    sha256 cellar: :any, x86_64_linux:  "41d53a706e58991fa9cd6c5a59dd392f457444476d07b7f402c4da16d44a5ea4"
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
