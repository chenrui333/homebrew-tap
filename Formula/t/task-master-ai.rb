class TaskMasterAi < Formula
  desc "AI task manager for Cursor, Lovable, Windsurf, Roo, and more"
  homepage "https://github.com/eyaltoledano/claude-task-master"
  url "https://registry.npmjs.org/task-master-ai/-/task-master-ai-0.43.1.tgz"
  sha256 "5b792287ec2e61d3428bf8bf680fe6df0fecfe77554342c01ac0feebad25c5a5"
  license "MIT" # should be "LicenseRef-MIT-with-commons-clause"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8e51cba853470ce9e10e34ec89a39f5ba6eafda34bffda22f750582ca3fd4e1f"
    sha256               arm64_tahoe:   "1d9c3f276d4c4376b55f9519a07ba8cddbf7d4e5ed189600f8aa79b305e30672"
    sha256               arm64_sequoia: "f0be0e51e7db3eca37c544cc0bb471beb49af4f6a0bd5e46f02e6051376f0dd1"
    sha256 cellar: :any, arm64_linux:   "e248ba2be45b36b1e1bc4faf634109935d428eb4363f3285ac10cb1e27c29e48"
    sha256 cellar: :any, x86_64_linux:  "c5373cf0cb8b4c050b82add720be3d21c5e50c5a242368803f33edc59b2381b5"
  end

  depends_on "node"

  on_macos do
    depends_on "pcre2"
  end

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec/"bin/task-master-ai", libexec/"bin/task-master-mcp"
    # Leave updates to Homebrew.
    (bin/"task-master").write_env_script libexec/"bin/task-master", TASKMASTER_SKIP_AUTO_UPDATE: "1"

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s

    node_modules = libexec/"lib/node_modules/task-master-ai"
    node_modules.glob("node_modules/@anthropic-ai/claude-code/vendor/ripgrep/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{arch}-#{os}" }
    node_modules.glob("node_modules/@anthropic-ai/claude-agent-sdk/vendor/ripgrep/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{arch}-#{os}" }
    node_modules.glob("node_modules/node-pty/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
    node_modules.glob("node_modules/tree-sitter-bash/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    if OS.mac?
      node_modules.glob("node_modules/@anthropic-ai/claude-agent-sdk/vendor/ripgrep/*/ripgrep.node").each do |node|
        # The SDK also ships rg; remove the shared object because its Mach-O install name cannot be relocated.
        rm node
      end
    end

    codex_arch = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    codex_os = OS.mac? ? "apple-darwin" : "unknown-linux-musl"
    codex_vendor = node_modules/"node_modules/@openai/codex/vendor"
    codex_vendor.each_child { |dir| rm_r(dir) if dir.basename.to_s != "#{codex_arch}-#{codex_os}" }
  end

  def caveats
    <<~EOS
      By default, Task Master sends the prompts and answers of its AI commands and
      your host name to its developers' Sentry account. To stop this, set the value
      to false in the .taskmaster/config.json of each project:
        "global": {
          "anonymousTelemetry": false
        }
      `task-master init` writes true there for a new project, so check it afterwards.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/task-master --version")

    output = shell_output("#{bin}/task-master models 2>&1", 1)
    assert_match "No configuration file found in project", output
  end
end
