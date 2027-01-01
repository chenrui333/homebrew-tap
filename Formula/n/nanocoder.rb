class Nanocoder < Formula
  desc "Local-first AI coding agent for the terminal"
  homepage "https://github.com/Nano-Collective/nanocoder"
  url "https://registry.npmjs.org/@nanocollective/nanocoder/-/nanocoder-1.33.0.tgz"
  sha256 "24d406848b3a8a86bc0d6aad5dbfe5e197bed1a76e3deb60ef48348a54b5c0b1"
  license "MIT"
  head "https://github.com/Nano-Collective/nanocoder.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    sha256 cellar: :any,                 arm64_tahoe:   "2c07a0df5b0eac308fbb48297b5978555280f5aae4917369d8709b5051e127de"
    sha256 cellar: :any,                 arm64_sequoia: "2c07a0df5b0eac308fbb48297b5978555280f5aae4917369d8709b5051e127de"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e20fbb8bf6d0f8caeb199c97106cdeba9d56fcaf9e70219eccbfb2e2150ee0ba"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "f40166a50862e8f17bdd00daed85b013f745cadeee106d28de57c23daa1d0fe4"
  end

  depends_on "node"
  depends_on "ripgrep"

  on_linux do
    depends_on "xsel"
  end

  deny_network_access!

  def prepare_package_json
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.delete("devDependencies")
    # Use Homebrew's ripgrep instead of the dependency's binary downloader.
    package_json.fetch("dependencies").delete("@vscode/ripgrep")
    (buildpath/"package.json").atomic_write(JSON.pretty_generate(package_json))
  end

  def fetch
    prepare_package_json
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    prepare_package_json
    rm_r buildpath/"npm-fetch" if (buildpath/"npm-fetch").exist?
    inreplace "dist/utils/fs/ripgrep-path.js",
              "const { rgPath } = await import('@vscode/ripgrep');",
              "const rgPath = '#{formula_opt_bin("ripgrep")}/rg';"
    system "npm", "install", "--offline", *std_npm_args

    node_modules = libexec/"lib/node_modules/@nanocollective/nanocoder/node_modules"
    node_modules.glob("**/clipboardy/fallbacks").each do |fallbacks|
      rm_r fallbacks
      next unless OS.linux?

      (fallbacks/"linux").mkpath
      ln_s formula_opt_bin("xsel")/"xsel", fallbacks/"linux/xsel"
    end

    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native = "#{os}-#{arch}"
    native += "-gnu" if OS.linux?
    node_modules.glob("**/@napi-rs/canvas-*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "canvas-#{native}"
    end

    bin.install_symlink libexec.glob("bin/*")
    generate_completions_from_executable(bin/"nanocoder", "completion")
  end

  def caveats
    <<~EOS
      The service runs the foreground skill daemon in #{var}/nanocoder.
      Configure its provider and trusted project skills in that directory before
      starting the service. For per-project daemons, use `nanocoder daemon start`
      from a project you have explicitly trusted instead.
    EOS
  end

  service do
    run [formula_opt_bin("node")/"node",
         opt_libexec/"lib/node_modules/@nanocollective/nanocoder/dist/daemon/entry.js"]
    working_dir var/"nanocoder"
    log_path var/"log/nanocoder.log"
    error_log_path var/"log/nanocoder.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nanocoder --version")

    (testpath/"package.json").write '{"name":"homebrew-nanocoder-test","version":"1.0.0"}'
    assert_match "Nanocoder project initialized successfully.", shell_output("#{bin}/nanocoder init")
    assert_path_exists testpath/"AGENTS.md"
    assert_match "Not running.", shell_output("#{bin}/nanocoder daemon status")
  end
end
