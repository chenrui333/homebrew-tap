class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.23.0.tgz"
  sha256 "c8e9b56dc81130c1b1948d69d0a7331d574e0b747aed6b745e11e215f4c3dfe3"
  # The bundled @anthropic-ai/claude-agent-sdk is "All rights reserved" by Anthropic.
  license all_of: ["Apache-2.0", :cannot_represent]
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ac4f0038c344364c931a9ff85b4b769246f7b598513ecf0ab1cb19cc1efb3a2a"
    sha256               arm64_tahoe:   "3dcf3197566249ee6eeaa3c351fcf760f79194bd9eca1af740941c05b4f4975e"
    sha256               arm64_sequoia: "3dcf3197566249ee6eeaa3c351fcf760f79194bd9eca1af740941c05b4f4975e"
    sha256 cellar: :any, arm64_linux:   "9610724e086c505ff97872650d46a5a71b758fc5aafdf11ef98330de993b13b6"
    sha256 cellar: :any, x86_64_linux:  "1d30f0e123b9a34bccb68b432808bd34ac22444704b898931550eb805926fc30"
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

    # Do not distribute the proprietary Claude Code program; Paseo only starts the `claude` in PATH.
    rm_r libexec.glob("lib/node_modules/@getpaseo/cli/node_modules/@anthropic-ai/claude-agent-sdk-*")

    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      Paseo does not include Claude Code, which is proprietary.
      Claude agents need a separately installed `claude` in your PATH:
        https://code.claude.com/docs/en/setup
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/paseo --version")
    output = shell_output("#{bin}/paseo --not-a-real-option 2>&1", 1)
    assert_match "not-a-real-option", output

    # The Claude provider must load without the program that the Agent SDK brings along.
    assert_empty libexec.glob("**/@anthropic-ai/claude-agent-sdk-*")
    provider = libexec/"lib/node_modules/@getpaseo/cli/node_modules/@getpaseo/server" /
               "dist/server/server/agent/providers/claude/agent.js"
    script = "import('#{provider}').then(() => console.log('provider loaded'))"
    assert_match "provider loaded", shell_output("#{formula_opt_bin("node")}/node -e \"#{script}\"")
  end
end
