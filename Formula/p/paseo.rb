class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.19.3.tgz"
  sha256 "c590e146d7015465a22d20aa2e8f6994750912025dd1cbc7d84746f8d04d3e53"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b4208df467078d42137af04eb1de96ac42ac52db10b4bfb093becb7481d721a7"
    sha256               arm64_tahoe:   "79761150733712fd75504ed99f8d64c74495b7f92a5adf0f149b2ae513d9b4ec"
    sha256               arm64_sequoia: "79761150733712fd75504ed99f8d64c74495b7f92a5adf0f149b2ae513d9b4ec"
    sha256 cellar: :any, arm64_linux:   "910a0476c0e32f21869a70f0fac1cbe7795f595949873a2d2fe2f44eb400629c"
    sha256 cellar: :any, x86_64_linux:  "971526574dc0441c1a6d2f55490b5d5d47fb36ccab73f33f2c41d7708fe313a7"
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
