class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.22.0.tgz"
  sha256 "cae694631ff3d76e22c4104e40b546ba85795760f79bb3fdc5831ed601d52013"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9557dfb7c45d37207e84a974852cea56c10ae7a93ef4e1d7cc80f2bc2bbe2b5b"
    sha256               arm64_tahoe:   "f205e21d77867b7ba6f7f28a673a88b305d171e1629b6d8c2c555083b7fdaec5"
    sha256               arm64_sequoia: "f205e21d77867b7ba6f7f28a673a88b305d171e1629b6d8c2c555083b7fdaec5"
    sha256 cellar: :any, arm64_linux:   "489987496ac3575748f9483f2dcccc668c6a372273c27cba302aedcac84e1664"
    sha256 cellar: :any, x86_64_linux:  "eb68d71b8fbe0b2ab78e82cb5f1c9f2624a1d9040853752c93ecda506246f9de"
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
