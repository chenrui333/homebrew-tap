class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.19.3.tgz"
  sha256 "c590e146d7015465a22d20aa2e8f6994750912025dd1cbc7d84746f8d04d3e53"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4fa504ce4550f5155815f0aca1410580b3f9f7e60e085a96acda372fc168c6c3"
    sha256               arm64_tahoe:   "89dd7c3045f2a489bfe3f2614352a64bab6ee27ca6797ab1351fbbf97cda1bf8"
    sha256               arm64_sequoia: "89dd7c3045f2a489bfe3f2614352a64bab6ee27ca6797ab1351fbbf97cda1bf8"
    sha256 cellar: :any, arm64_linux:   "aa9d5b8f1c5a6a2b417028a9cb256e3e2618c13aa84e56ab75d27ef60645bd1d"
    sha256 cellar: :any, x86_64_linux:  "be71f71302c7098725f52233d6ed8bd47079ad7360c3a46081c5092f6b3d79bb"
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
