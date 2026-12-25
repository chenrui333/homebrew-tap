class Projscan < Formula
  desc "Instant codebase insights for any repository"
  homepage "https://github.com/abhiyoheswaran1/projscan"
  url "https://github.com/abhiyoheswaran1/projscan/archive/refs/tags/v5.1.0.tar.gz"
  sha256 "d00481c826ffae4159292ba12c37d301ff6643b41385b4185b76783588cafb6f"
  license "MIT"
  head "https://github.com/abhiyoheswaran1/projscan.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1c77571df06e981a93b7323cc9e54f4c16f8599aa8164d1b88cf8854fc9b8df4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b5a7899f926e9d74bcca9d0dbdf4348bb3452c2b6f6a9f1feb2e239a18dd5e35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4e01092f0947081840006c34a4e0ac025ac043d4cbfb06d123324e0fa8f28be8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b15cf3dcc4a6a29b378b286e272592928f9e00de3438482b8975f32ed5355959"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "1046a3d94249d4092c5d49e8fc955e4f450dde0512ddea26cf5310331797c6f6"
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
