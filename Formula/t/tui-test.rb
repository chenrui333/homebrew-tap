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
    manifest_sha256 "9da84a5920614bfe917f492801d5f2c5923176910e80ce7909311944222b8d65"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1c14ea3e1b78f12c30f8bb88f2eeb9a0586726b1540e6d2751b9f921f5a8cf61"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2e38ef8bda7ea45b6465b6a1a78d10bfd9efbe87f6510058ef868d75dcb4acda"
    sha256 cellar: :any,                 arm64_linux:   "5d8d15f1387aecac671ea245ddf095028a8db5ac5e1e5cc87f4e3da716136aa9"
    sha256 cellar: :any,                 x86_64_linux:  "2fb035ad9b79d234bd453d54e874daef5116356fb1396c57d02c72ff31a730a7"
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
