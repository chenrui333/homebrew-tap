class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.21.5.tgz"
  sha256 "1e5630130cdd19fe2923e0f45b7dea18437a698b549a596f231397853aebd503"
  license "AGPL-3.0-only"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c1f7a0f13aee27017d013d0ef391fbbbb3b3bf7c63cb1bcf616e3f6f8efe954a"
    sha256               arm64_tahoe:   "49721e0549207e6c763d3bdb34b4b2b10cd09c6565acc5297229455aaacfadf4"
    sha256               arm64_sequoia: "49721e0549207e6c763d3bdb34b4b2b10cd09c6565acc5297229455aaacfadf4"
    sha256 cellar: :any, arm64_linux:   "f78edb69ec357949df550279bf28c70652ba06c308b3d0122190533864e76d67"
    sha256 cellar: :any, x86_64_linux:  "167dd418695201527dea75bd71595555d94358be7510fe39f40672a8b24c634f"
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
