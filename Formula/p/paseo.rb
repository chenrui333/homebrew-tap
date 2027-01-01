class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.23.2.tgz"
  sha256 "2cab36abb481b33426975ae1a886baa8aac02648a7b4a84b3ec5e1375a77b288"
  # The bundled @anthropic-ai/claude-agent-sdk is "All rights reserved" by Anthropic.
  license all_of: ["Apache-2.0", :cannot_represent]

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4e26cef67631eef1b3da9bb2d566d0f6aee789d20825f6e424b9c9ac6daec79e"
    sha256 cellar: :any, arm64_tahoe:   "d25d3cf8f7b2ed3ca0da4ed002f7d3c484bd7d314cbca4fc5aaf7669b741da19"
    sha256 cellar: :any, arm64_sequoia: "d25d3cf8f7b2ed3ca0da4ed002f7d3c484bd7d314cbca4fc5aaf7669b741da19"
    sha256 cellar: :any, arm64_linux:   "e2564bdc59b4d0beb18487565ae2fa8160a08dad10aedc5976e69ecfe7e0f3fe"
    sha256 cellar: :any, x86_64_linux:  "5c5c3a03214a8df4338c55817861f7dc9d159c502d8823dfd3bd983f2d3f5173"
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
