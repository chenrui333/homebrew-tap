class TuiTest < Formula
  desc "Control, inspect, test, and record applications in a headless terminal"
  homepage "https://github.com/microsoft/tui-test"
  url "https://github.com/microsoft/tui-test.git",
      tag:      "0.1.2",
      revision: "7ff76f8367ec7ed888075d20be03ff7c69c79d9b"
  license all_of: ["MIT", "OFL-1.1"]
  revision 1
  head "https://github.com/microsoft/tui-test.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3ec954a7afe6fee77316088ee28afdb06971e75ec3271e8b4b2284d91ba87eee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "93563acb8e123f1522d56f2ae2df179d8e925ffffbfe03af3a62c1d49f1b3233"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "00481d323810e85c5486a4e74ffda33120d07bf35b2a4e1e620859a280849226"
    sha256 cellar: :any,                 arm64_linux:   "1b1c4e398616b332b902ce4cd52d6a260d7174b779d96eec003e0f178dd41771"
    sha256 cellar: :any,                 x86_64_linux:  "bbb2e9f925b6a580092d5b0b1193ce9e42b7a964293f40eea9961685df2d3a44"
  end

  depends_on "rust" => :build
  depends_on "zig@0.16" => :build

  resource "ghostty" do
    url "https://github.com/ghostty-org/ghostty/archive/22d13172cde98a0a4dda05d3d6a3fcb0dd8ed018.tar.gz"
    sha256 "5fdb21d3744ce76dfaefb0e25fd113540906939752627a4193b88520e126c389"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    resource("ghostty").stage buildpath/"ghostty"
    ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/"zig-cache"
    # Keep Ghostty's version detection from reading the tag of the enclosing tui-test checkout.
    ENV["GIT_CEILING_DIRECTORIES"] = buildpath.to_s
    cd "ghostty" do
      system "zig", "build", "--fetch=all", "-Demit-lib-vt=true", "-Dapp-runtime=none",
                    "-Demit-xcframework=false"
    end
  end

  def install
    ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/"zig-cache"
    # Keep Ghostty's version detection from reading the tag of the enclosing tui-test checkout.
    ENV["GIT_CEILING_DIRECTORIES"] = buildpath.to_s
    ENV["GHOSTTY_SOURCE_DIR"] = buildpath/"ghostty"
    # Keep the CLI's Ghostty, Rio, xterm.js, and bundled recording-font features.
    # The tagged source includes the MIT xterm.js bundles and licensed font assets.
    system "cargo", "install", *std_cargo_args(path: "crates/tui-test-cli")
    pkgshare.install "crates/tui-test/assets"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tui-test --version")
    ENV["TUI_TEST_SESSION"] = "homebrew"
    begin
      system bin/"tui-test", "open", "--shell", "bash", "--backend", "ghostty"
      system bin/"tui-test", "submit", "printf 'homebrew-terminal-%s\\n' ready"
      system bin/"tui-test", "expect", "text", "homebrew-terminal-ready", "--timeout", "10000"
      assert_match "homebrew-terminal-ready", shell_output("#{bin}/tui-test text")
    ensure
      system bin/"tui-test", "--session", ENV.fetch("TUI_TEST_SESSION"), "daemon", "stop"
    end
  end
end
