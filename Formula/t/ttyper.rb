class Ttyper < Formula
  desc "Terminal-based typing test"
  homepage "https://github.com/max-niederman/ttyper"
  url "https://github.com/max-niederman/ttyper/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "f7e4ff2f803483b17f35aa0c02977326a0546a95f5b465b4dd34ff17e45b4021"
  license "MIT"
  head "https://github.com/max-niederman/ttyper.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0b5069c56714f5b92f37b7d5f4fbda428b8b41c5355c61713f67d977ef4aeccb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5f5d15151eb2bd16739c85ba6b5f7c7f11b5f1eee2796f27c3aa66bea7497e19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ca6858ee9de7b82048330d75f453cf634d1fdc551929148405c62c51894237f1"
    sha256 cellar: :any,                 arm64_linux:   "b57317669d638973a830c96d40c40e3efa362b2be299a7de8e2068f8291012f9"
    sha256 cellar: :any,                 x86_64_linux:  "45e3b1b5598d59f76fab9a87ec3170a125bff68b5bd6eb8f34c56a6c3a9ac7d9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ttyper --version")

    config_dir = testpath/(OS.mac? ? "Library/Application Support" : ".config")/"ttyper"
    (config_dir/"language").mkpath
    (config_dir/"language/homebrew").write "brew\nbottle\n"
    (config_dir/"config.toml").write "default_language = \"homebrew\"\n"

    output = shell_output("#{bin}/ttyper --debug --list-languages 2>&1")
    assert_match 'default_language: "homebrew"', output
    languages = output.lines(chomp: true)
    assert_includes languages, "english200"
    assert_includes languages, "homebrew"
  end
end
