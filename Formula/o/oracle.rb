class Oracle < Formula
  desc "Ask GPT-5 Pro with custom context and files"
  homepage "https://askoracle.dev"
  url "https://github.com/steipete/oracle/archive/refs/tags/v0.28.0.tar.gz"
  sha256 "99618a3d451adc05af1a333e18635742ea489cf9d1762c48007027266e978783"
  license "MIT"
  version_scheme 1
  head "https://github.com/steipete/oracle.git", branch: "main"

  # The withdrawn 1.x tags from 2025 sort above the current 0.x versions.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ded9b026c0fbbd884485899d621b09e2e9fb54f8cd0b3f2e200d6f8d6dca8d47"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "eacaba84095126710996d297a2d01ac7cfbbad7a65d939eabb3f76e0cdc2391e"
    sha256 cellar: :any,                 arm64_linux:   "1941e349e05f04fbfbc5f50c43b18057519fa1d09ddaa621519377e0eaae2bd0"
    sha256 cellar: :any,                 x86_64_linux:  "dbae7313df1d6593f89daa6e96baf6836a2f08f869cf7a3975b0a7323196d418"
  end

  depends_on "pnpm" => :build
  depends_on "typescript" => :build
  depends_on "node"

  on_macos do
    depends_on "terminal-notifier"
  end

  on_linux do
    depends_on "xsel"
  end

  deny_network_access!

  def fetch
    # Keep the runtime packages apart, so that `install` needs no pruning.
    mkdir "runtime"
    cp [".npmrc", "package.json", "pnpm-lock.yaml", "pnpm-workspace.yaml"], "runtime"
    cd "runtime" do
      system "pnpm", "install", "--prod", "--frozen-lockfile", "--ignore-scripts"
    end
    system "pnpm", "install", "--frozen-lockfile", "--ignore-scripts"
  end

  def install
    # Use Homebrew's compiler instead of the prebuilt one from npm.
    system formula_opt_bin("typescript")/"tsc", "-p", "tsconfig.build.json"
    system "npm", "run", "build:vendor"

    # Drop the prebuilt clipboard programs. `pbcopy` or `xsel` does the work.
    rm_r buildpath.glob("runtime/node_modules/.pnpm/clipboardy@*/node_modules/clipboardy/fallbacks").fetch(0)

    toasted_notifier = buildpath.glob("runtime/node_modules/.pnpm/toasted-notifier@*/" \
                                      "node_modules/toasted-notifier").fetch(0)
    if OS.mac?
      bundled_notifier = "path.join( __dirname, '../vendor/mac.noindex/" \
                         "terminal-notifier.app/Contents/MacOS/terminal-notifier' )"
      inreplace "#{toasted_notifier}/notifiers/notificationcenter.js",
                bundled_notifier,
                "'#{formula_opt_bin("terminal-notifier")}/terminal-notifier'"
    end
    rm_r "#{toasted_notifier}/vendor"

    libexec.install "assets-oracle-icon.png", "dist", "package.json", "runtime/node_modules"
    chmod 0755, libexec/"dist/bin/oracle-cli.js"
    chmod 0755, libexec/"dist/bin/oracle-mcp.js"

    bin.install_symlink libexec/"dist/bin/oracle-cli.js" => "oracle"
    bin.install_symlink libexec/"dist/bin/oracle-mcp.js" => "oracle-mcp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oracle --version")

    ENV["ORACLE_HOME_DIR"] = testpath/".oracle"
    (testpath/"notes.txt").write "The kettle is ready."
    output = shell_output("#{bin}/oracle --engine browser --prompt 'Homebrew smoke' " \
                          "--file notes.txt --dry-run json")

    preview = JSON.parse(output)
    assert_equal "browser", preview.fetch("engine")
    assert_match "Homebrew smoke", preview.fetch("composerText")
    assert_match "The kettle is ready.", preview.fetch("composerText")
    refute_path_exists testpath/".oracle/sessions"
  end
end
