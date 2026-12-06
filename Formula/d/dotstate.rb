class Dotstate < Formula
  desc "Modern and secure dotfile manager"
  homepage "https://dotstate.serkan.dev"
  url "https://github.com/serkanyersen/dotstate/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "935f68e71f21acfabc46f569ae7f1dd2175bb333c556cd0de9b744eb30f5ae63"
  license "MIT"
  revision 1
  head "https://github.com/serkanyersen/dotstate.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "04d176e6a64e1f5be425b30b55256f6004365e345cd5fb3325baafa99e0b7328"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b8b1027e866c54e08d842eb8894eb2549730047ede2ff2de1eabdaa92c550051"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1db01e22b8c12ee38472d6679791c863f34fed21169ce22d64360f2159029551"
    sha256 cellar: :any,                 arm64_linux:   "ef29dd5107dbd420f4809f280cdc72fd6e1179271a559c94df78bb4a91d59a89"
    sha256 cellar: :any,                 x86_64_linux:  "1c55d371d711a16155d8d5a696cb3a642ff9429ee9092b75d1a8d42db0d165d2"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"dotstate", "completions")
  end

  test do
    repo = testpath/".config/dotstate/storage"
    repo.mkpath
    (repo/".dotstate-profiles.toml").write <<~TOML
      version = 2

      [common]
      synced_files = []

      [[profiles]]
      name = "default"
      synced_files = []
      packages = []
    TOML

    assert_match version.to_s, shell_output("#{bin}/dotstate --version")
    assert_match "No files are currently synced", shell_output("#{bin}/dotstate list")
  end
end
