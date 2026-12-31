class But < Formula
  desc "Standalone GitButler command-line Git client"
  homepage "https://docs.gitbutler.com/cli-overview"
  url "https://github.com/gitbutlerapp/gitbutler/archive/refs/tags/release/0.23.8.tar.gz"
  sha256 "21156e517ad7bf1edce91883bd88d13295c70c0a24eac844a1f1e5a7b1bd1cce"
  # Functional Source License 1.1 with a future MIT grant, not current MIT.
  license :cannot_represent
  head "https://github.com/gitbutlerapp/gitbutler.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8aaa1b2d1bdba79a6cdf77f275a775acea81c4b4e5e60bec3d0d6e09883a76dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "44ea400074fd6dca3183c87aaffb710c1c53e2456016b99db655517558cde11b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2fbb0d4b05bef29f0ac5b120a249ed5fd4a28a17b897ed273b5adc203ee4b8e6"
    sha256 cellar: :any,                 arm64_linux:   "a19088ace87c57bd6d53434fbe619c0df277d014fe4e5949470861e8ecec778d"
    sha256 cellar: :any,                 x86_64_linux:  "5ee376f9d74fd0460e22ddfb17a06902cbf5b4411c8686f7d3323b89fe15d34d"
  end

  depends_on "openssl@4" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "zstd"

  on_linux do
    depends_on "dbus"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["VERSION"] = version.to_s
    ENV["CHANNEL"] = "release"
    ENV["OPENSSL_NO_VENDOR"] = "1"
    ENV["ZSTD_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args(path: "crates/but"), "--features", "packaged-but-distribution"
    generate_completions_from_executable(bin/"but", "completions")
    pkgshare.install "LICENSE.md"
  end

  def caveats
    <<~EOS
      This installs only the source-built standalone CLI, not GitButler.app.
      The gitbutler cask also links a command called `but`; unlink that command
      before linking this formula if the desktop application is installed.
      GitButler is licensed under FSL-1.1-MIT; see #{pkgshare}/LICENSE.md.
    EOS
  end

  test do
    ENV["NO_BG_TASKS"] = "1"
    assert_match version.to_s, shell_output("#{bin}/but --version")
    system "git", "init", "--initial-branch=main"
    system "git", "config", "user.name", "Homebrew Test"
    system "git", "config", "user.email", "test@example.com"
    (testpath/"fixture.txt").write "initial\n"
    system "git", "add", "fixture.txt"
    system "git", "commit", "-m", "Homebrew fixture"
    (testpath/"untracked.txt").write "local change\n"
    assert_match "untracked.txt", shell_output("#{bin}/but status --json")
  end
end
