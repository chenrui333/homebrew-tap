class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.18.1.tgz"
  sha256 "360c7f81260d43b39f106cfe3a5a829f35daccc0daa06b1d371997479fbf41f7"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0b476e04f3471c53ef14a6380361b617e04306ea782edf6829007202ae3185c2"
    sha256               arm64_tahoe:   "18c0ab87ac1409c5a522fc11010870860da4203d94a02ef3f3e7d1a9c689f7e6"
    sha256               arm64_sequoia: "18c0ab87ac1409c5a522fc11010870860da4203d94a02ef3f3e7d1a9c689f7e6"
    sha256 cellar: :any, arm64_linux:   "26c9baea74b1f77c26fe466626913adb9ee2680412c18a9cee92f7210d8d005c"
    sha256 cellar: :any, x86_64_linux:  "174bda8e84fe59f0ee46b7bea3cd223e7095edc3a1407bdf7eb1e42bd108bfdf"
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
