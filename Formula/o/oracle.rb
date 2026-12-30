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
    manifest_sha256 "b02eae42a8745bf9f0d616fb33318765701febd1bdbd6f3f2088a706986332db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "da5512ecac1bf7f2dbe136a3d75724dde7bb0aab92ededce8cb331aa0d503a79"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e6540742afc881a9909d3097ee84bcdfbef4e547da5f77d1efdddcbbc8d09374"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "952a85b57f0cdccb48a57b56b251e774a9f67041dafc9fd632e764818718b82e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "27df7e3d9ec6ea7204944aaa4d1aa3c9e7477242b48a28bfed7a017ac12a2281"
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
