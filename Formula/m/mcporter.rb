class Mcporter < Formula
  desc "TypeScript runtime and command-line toolkit for the Model Context Protocol"
  homepage "https://github.com/openclaw/mcporter"
  url "https://registry.npmjs.org/mcporter/-/mcporter-0.18.0.tgz"
  sha256 "271428633ea1d06caa4ae51845ac95cf00b21ca4a2aacfe1315ae0ea501b729c"
  license "MIT"
  head "https://github.com/openclaw/mcporter.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "267f8da0eb40211d386539d4ce7da7e3b5e3649c58ceb2ed17c2422cd851b3ef"
    sha256 cellar: :any,                 arm64_tahoe:   "b85234c81b0ddb34233b00bd9a8175e319db89f03da187a1a3f3476844757f24"
    sha256 cellar: :any,                 arm64_sequoia: "b85234c81b0ddb34233b00bd9a8175e319db89f03da187a1a3f3476844757f24"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a07fb1ef06ab4fa944d7bb4aae1af20e34ecb01fcbf85b0f6b6b02e7dbd78eac"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "bc72adc9a44373ef3b2fd54a20394c704ad75e63e4f5fc26f47ad2de1d9a32b4"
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
