class Paseo < Formula
  desc "Control your AI coding agents from the command-line"
  homepage "https://github.com/getpaseo/paseo"
  url "https://registry.npmjs.org/@getpaseo/cli/-/cli-0.23.3.tgz"
  sha256 "4158f1c1a7d701ed1030e66be5e9da4f8f9bcc26bbd3a85fcf927933bc917e5e"
  # The bundled @anthropic-ai/claude-agent-sdk is "All rights reserved" by Anthropic.
  license all_of: ["Apache-2.0", :cannot_represent]

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "04abf85f38c9fcbf9f0e86902f46c826feb1f7c180e3dc28d5866def48a8357d"
    sha256 cellar: :any, arm64_tahoe:   "7e1534b93d5d8e4c1ebabfda1559c483b5b7e022126921c69fdd238a0909d2f4"
    sha256 cellar: :any, arm64_sequoia: "7e1534b93d5d8e4c1ebabfda1559c483b5b7e022126921c69fdd238a0909d2f4"
    sha256 cellar: :any, arm64_linux:   "1fd183196ce06edadd1571419335d1005a77e117cb0b05b71c672907acc3afc0"
    sha256 cellar: :any, x86_64_linux:  "9a00ded0ca59064742a91f907561cbd4ce69d2cda358f328b031890b3a3b4bb6"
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
