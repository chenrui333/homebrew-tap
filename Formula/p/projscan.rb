class Projscan < Formula
  desc "Instant codebase insights for any repository"
  homepage "https://github.com/abhiyoheswaran1/projscan"
  url "https://github.com/abhiyoheswaran1/projscan/archive/refs/tags/v5.1.1.tar.gz"
  sha256 "87b89afaed7344d09527236b09dc64c1c84063d14ed8cd3e044b6cac1feaa9d4"
  license "MIT"
  head "https://github.com/abhiyoheswaran1/projscan.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7d52f8648afdeb919118fc7b773ee0759555d86abd2005b4a6ff960087077567"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3d2b29db94e976129ddb2a893432bd677548de69bf30151caec37d61ae859460"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fa25d995d5611937503096ab7845e9de6ff80689b605e22fd79c32132a05ae54"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "677641df233ff9dfc0cbbf7280d4154aedba38708d1fc6806771a5c28ee76ee1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "d05f0b7a17b63a4a6e7ecacedd2cf72c6c94ee49b31fd706202a09114d57eb81"
  end

  depends_on "binaryen" => :build
  depends_on "pkgconf" => :build
  depends_on "tree-sitter-cli" => :build
  depends_on "node"
  depends_on "vips"

  # `npm run build` compiles tree-sitter-kotlin/swift wasm with tree-sitter-cli's wasi-sdk,
  # which it would otherwise download at build time.
  resource "wasi-sdk" do
    on_macos do
      on_arm do
        url "https://github.com/WebAssembly/wasi-sdk/releases/download/wasi-sdk-34/wasi-sdk-34.0-arm64-macos.tar.gz"
        sha256 "9c59398106b417f8f14913380fdf0097a8cc0ff4af9eb3ce0065a859e88d49e9"
      end
      on_intel do
        url "https://github.com/WebAssembly/wasi-sdk/releases/download/wasi-sdk-34/wasi-sdk-34.0-x86_64-macos.tar.gz"
        sha256 "87d27fa8adc68dee59bfbf2e22a6d34ef717c34d6bf1d8af2a56fc929d9ce0eb"
      end
    end
    on_linux do
      on_arm do
        url "https://github.com/WebAssembly/wasi-sdk/releases/download/wasi-sdk-34/wasi-sdk-34.0-arm64-linux.tar.gz"
        sha256 "f7e243dff54d60bcc576e94d6166b69f410f2500ae4a9ceef34315be10e77971"
      end
      on_intel do
        url "https://github.com/WebAssembly/wasi-sdk/releases/download/wasi-sdk-34/wasi-sdk-34.0-x86_64-linux.tar.gz"
        sha256 "b761e3a0721dbae9c09a0059e5fdb2bf917d1b4a8a7b430fb3b5aafb0984b2c4"
      end
    end
  end

  deny_network_access!

  def fetch
    # Use Homebrew's Node headers instead of letting node-gyp fetch them during builds.
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    ENV["SHARP_FORCE_GLOBAL_LIBVIPS"] = "1"

    # Dev dependencies (including tree-sitter-cli's binary download) are installed into buildpath here.
    system "npm", "pkg", "delete", "scripts.prepare"
    system "npm", "install", "--include=dev", *std_npm_args(prefix: false, ignore_scripts: false)
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")

    tree_sitter_cli = buildpath/"node_modules/tree-sitter-cli/tree-sitter"
    rm tree_sitter_cli
    ln_sf formula_opt_bin("tree-sitter-cli")/"tree-sitter", tree_sitter_cli

    resource("wasi-sdk").stage(buildpath/"wasi-sdk")
    ENV["TREE_SITTER_WASI_SDK_PATH"] = buildpath/"wasi-sdk"
    ENV["TREE_SITTER_BINARYEN_PATH"] = formula_opt_prefix("binaryen")
    system "npm", "run", "build"
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args

    node_modules = libexec/"lib/node_modules/projscan/node_modules"
    cd libexec/"lib/node_modules/projscan" do
      system "npm", "rebuild", "tree-sitter-go", "tree-sitter-java",
             "tree-sitter-python", "tree-sitter-ruby", "--build-from-source"
    end
    rm_r node_modules.glob("tree-sitter-*/prebuilds")

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/projscan --version")

    (testpath/"package.json").write <<~JSON
      {
        "name": "projscan-test",
        "version": "1.0.0"
      }
    JSON
    (testpath/"src").mkpath
    (testpath/"src/index.js").write "console.log('hello');\n"

    output = shell_output("cd #{testpath} && #{bin}/projscan doctor --format json")
    assert_match "\"health\"", output
    assert_match "\"score\"", output
  end
end
