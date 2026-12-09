class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.20.2.tgz"
  sha256 "cd4f3bc68500fad3274f69c3a2a886555321fa12fdee06ce70b2c30347f99437"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "899d80288ecfc2c6561895a15dbb127537050dd037b858fdb292e5450bb4eb39"
    sha256               arm64_tahoe:   "5090a27c69e24b4c3fd6eb029f2add3217979180b4b588b2953b910c711b0b0c"
    sha256               arm64_sequoia: "5090a27c69e24b4c3fd6eb029f2add3217979180b4b588b2953b910c711b0b0c"
    sha256 cellar: :any, arm64_linux:   "b6af736176931e76fa224a2ae216ac7b19fea49ee4a714e2e24c3eb93da3ce88"
    sha256 cellar: :any, x86_64_linux:  "75a251e56598f7c702c4f642120ef60fd5fa119335b51e75083c24be7e09c9fa"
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
