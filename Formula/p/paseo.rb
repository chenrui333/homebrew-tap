class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.21.6.tgz"
  sha256 "320c3aeafa1ce2b69cb03324d3871b78c2ac42339b79fe0e1c5c554e9ee7eca9"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3d4276bc53d921d53b485dfcc9bfb2e7ef1ed20e067ad45a0191e4c57e6cd7fa"
    sha256               arm64_tahoe:   "b6d0f33df4699e63997a694e07a6168c4da804cf06b852f487ad7ff9dbbfc6e4"
    sha256               arm64_sequoia: "b6d0f33df4699e63997a694e07a6168c4da804cf06b852f487ad7ff9dbbfc6e4"
    sha256 cellar: :any, arm64_linux:   "b533c98ecc3f22d70f9f2851045331d51e5ab3be38b91c7cf17c5dd52c4b2ae8"
    sha256 cellar: :any, x86_64_linux:  "26b7b861c6b08d1e5d133d54394d2d355038bcd7930c4643182589d65418f02b"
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
