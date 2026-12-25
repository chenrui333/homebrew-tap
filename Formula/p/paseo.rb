class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.22.4.tgz"
  sha256 "7f21ff46ab9e4958b5924435604fe3b13f03d3f9e2eebd55b49a4580d2e655e7"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4a48d55d4bd7844d0a94ba16246af51639d3dcf167daf3ad12f3f92e2ca082da"
    sha256               arm64_tahoe:   "8e062b47bbe833fb9ae107addadf743fb5c33ed8a4d8864010ac91ebc3acd7c4"
    sha256               arm64_sequoia: "8e062b47bbe833fb9ae107addadf743fb5c33ed8a4d8864010ac91ebc3acd7c4"
    sha256 cellar: :any, arm64_linux:   "48f5f771d6d62522e2af1a20e5f8131e0074fe9297f61da16298276eec1e5cc9"
    sha256 cellar: :any, x86_64_linux:  "31830153b0e679c5c573ed7e9b928a93718315378ac7cd47abf3960b67c00114"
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
