class Mcporter < Formula
  desc "TypeScript runtime and command-line toolkit for the Model Context Protocol"
  homepage "https://github.com/openclaw/mcporter"
  url "https://registry.npmjs.org/mcporter/-/mcporter-0.18.0.tgz"
  sha256 "271428633ea1d06caa4ae51845ac95cf00b21ca4a2aacfe1315ae0ea501b729c"
  license "MIT"
  head "https://github.com/openclaw/mcporter.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d0a06a2f40afcd52244aa7d35367a3e48e85125f18d63b24c17fd25e1f37e01e"
    sha256 cellar: :any,                 arm64_tahoe:   "b0d20e4daff5f1b5fdae7394e6ee59c0460dae78e00e0c7257b4b9b063a09266"
    sha256 cellar: :any,                 arm64_sequoia: "b0d20e4daff5f1b5fdae7394e6ee59c0460dae78e00e0c7257b4b9b063a09266"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "103bc29629b0b9e5105b191210d40f9ac931d961c12782c716e40c1afde4d04f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "9d992025fb2437a761fdfde44a196e422b8c4156c7b222550ef8d8842a4e022f"
  end

  depends_on "node"

  deny_network_access!

  def prepare_package_json
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.delete("devDependencies")
    (buildpath/"package.json").atomic_write(JSON.pretty_generate(package_json))
  end

  def fetch
    prepare_package_json
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    prepare_package_json
    rm_r buildpath/"npm-fetch" if (buildpath/"npm-fetch").exist?
    system "npm", "install", "--offline", *std_npm_args

    node_modules = libexec/"lib/node_modules/mcporter/node_modules"
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native = "#{os}-#{arch}"
    native += "-gnu" if OS.linux?
    node_modules.glob("**/@rolldown/binding-*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "binding-#{native}"
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  service do
    run [opt_bin/"mcporter", "daemon", "start", "--foreground"]
    keep_alive true
    log_path var/"log/mcporter.log"
    error_log_path var/"log/mcporter.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcporter --version")

    config = testpath/"mcporter.json"
    config.write '{"mcpServers":{},"imports":[]}'
    node = formula_opt_bin("node")/"node"
    output = shell_output("#{bin}/mcporter --config #{config} config add brew-test --command #{node}")
    assert_match "Added 'brew-test'", output
    servers = JSON.parse(shell_output("#{bin}/mcporter --config #{config} config list --json")).fetch("servers")
    assert_equal "brew-test", servers.fetch(0).fetch("name")
    assert_equal "stdio", servers.fetch(0).fetch("transport")
    assert_equal node.to_s, servers.fetch(0).fetch("command")
  end
end
