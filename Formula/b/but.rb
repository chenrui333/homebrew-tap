class But < Formula
  desc "Standalone GitButler command-line Git client"
  homepage "https://docs.gitbutler.com/cli-overview"
  url "https://github.com/gitbutlerapp/gitbutler/archive/refs/tags/release/0.23.5.tar.gz"
  sha256 "4eb588359948699057c80426840024c3e824c89a5d3136ecbb7f1af8f1c7818a"
  # Functional Source License 1.1 with a future MIT grant, not current MIT.
  license :cannot_represent
  revision 1
  head "https://github.com/gitbutlerapp/gitbutler.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f2cb41d4905b63586a2f16beff7f53124a9329dcfb54f87095911b2483ad40b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a2043b67c2b68e2ba62f960a53d65f9c18b639e2ebb1aed7ccc8cb685e35be2b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "27aca727981e7a3ee33fc447c539c08b0c64eb86319bdef33fa131feb0876fbb"
    sha256 cellar: :any,                 arm64_linux:   "ffffaf21a595843b9a06ffaa8df5528abd095eac4003d2ad86b2dc5655bfc5d5"
    sha256 cellar: :any,                 x86_64_linux:  "dcf09c1898beef17e79abe3e0594232408bef990c8c09bd08a8b6359ea8ec662"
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
