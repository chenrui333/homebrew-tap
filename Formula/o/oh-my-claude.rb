class OhMyClaude < Formula
  desc "Teams-first multi-agent orchestration for Claude Code"
  homepage "https://github.com/Yeachan-Heo/oh-my-claudecode"
  url "https://registry.npmjs.org/oh-my-claude-sisyphus/-/oh-my-claude-sisyphus-5.30.1.tgz"
  sha256 "eeb5c6a73ee338549bdc7a1548151d4b570b6ce35b2ee715258c6ef6f3dfe70e"
  license "MIT"
  revision 1
  head "https://github.com/Yeachan-Heo/oh-my-claudecode.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2dd65253751c9b967885fd8afc53e54167625035fa179aafe7e8321796f369a0"
    sha256 cellar: :any, arm64_tahoe:   "aeb06139b43aa87bdffb9e2674cb79c6d9ff9e945e40291ba225285e753a641d"
    sha256 cellar: :any, arm64_sequoia: "670823527021f1cc23a3f9dd660c56c56040005ed8633a863e1966c42801df00"
    sha256 cellar: :any, arm64_linux:   "53d721b7a569292ac20533b4ffec834867c4aff0c5c9a4d1a92a6d9648afbcd0"
    sha256 cellar: :any, x86_64_linux:  "fb9435a260e88d49d4d4bbcec542269f679bc8f0321e8116817d9e76bf90117a"
  end

  depends_on "python@3.14" => :build # for node-gyp
  depends_on "node"

  deny_network_access!

  def fetch
    # Leave out the clients for WhatsApp, which bring in GPL-3.0 code, and Zalo. Upstream does not document either.
    system "npm", "pkg", "delete", *%w[baileys qrcode-terminal zca-js].map { |name| "optionalDependencies.#{name}" }
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    rm_r buildpath/"npm-fetch"
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove vendored prebuilt ripgrep binaries that cause Mach-O relocation failures
    package = libexec/"lib/node_modules/oh-my-claude-sisyphus"
    vendor_dir = package/"node_modules/@anthropic-ai/claude-agent-sdk/vendor"
    rm_r(vendor_dir) if vendor_dir.exist?

    # `npm install` does not run install scripts here, so build the native modules directly.
    cd package/"node_modules/better-sqlite3" do
      node_gyp = formula_opt_libexec("node")/"lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js"
      system "node", node_gyp, "rebuild", "--release", "--nodedir=#{formula_opt_prefix("node")}",
             "--jobs=#{ENV.make_jobs}"
      mv "build/Release/better_sqlite3.node", "."
      rm_r "build"
      (Pathname.pwd/"build/Release").install "better_sqlite3.node"
    end
    return unless OS.mac?

    # Upstream only builds this module on macOS, where `omc team` needs it.
    cd package do
      system "node", "scripts/build-contained-fs.mjs", "--headers=#{formula_opt_include("node")}/node"
      other_arch = Hardware::CPU.arm? ? "x64" : "arm64"
      rm "native/contained-fs-darwin-#{other_arch}.node"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/omc --version")

    output = shell_output("#{bin}/omc test-prompt 'Format a JSON record.'")
    assert_match "Enhanced prompt:\nFormat a JSON record.", output

    (testpath/".omc/wiki/brewing.md").write <<~MARKDOWN
      ---
      title: Brewing
      ---
      Hops add bitterness to the wort.
    MARKDOWN
    assert_match "indexed 1 documents", shell_output("#{bin}/omc memory index")
    assert_match "wiki:brewing", shell_output("#{bin}/omc memory search bitterness")

    if OS.mac?
      arch = Hardware::CPU.arm? ? "arm64" : "x64"
      addon = libexec/"lib/node_modules/oh-my-claude-sisyphus/native/contained-fs-darwin-#{arch}.node"
      script = "console.log(require('#{addon}').processStartTime(process.pid).seconds > 0)"
      assert_equal "true", shell_output("#{formula_opt_bin("node")}/node -e \"#{script}\"").strip
    end
  end
end
