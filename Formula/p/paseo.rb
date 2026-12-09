class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.20.2.tgz"
  sha256 "cd4f3bc68500fad3274f69c3a2a886555321fa12fdee06ce70b2c30347f99437"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "57fc57248e54f5acc2d3d30ca5eccced8f4de3f451bb0bda74187f18894cddd3"
    sha256               arm64_tahoe:   "8b8b27d77d26fc2d2a119f549cff8433768d5220904161ecd5bbf1b7a385e7d0"
    sha256               arm64_sequoia: "8b8b27d77d26fc2d2a119f549cff8433768d5220904161ecd5bbf1b7a385e7d0"
    sha256 cellar: :any, arm64_linux:   "caa8d914d4682a7f1d80cf4cc57500ee22cb0eeab4a8332e2c0437592ae63c1a"
    sha256 cellar: :any, x86_64_linux:  "21eceb09fab30e63d71db7a212dc49da09f56ecfe7af268077f9ff0379b7f70b"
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
