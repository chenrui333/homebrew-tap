class Tatuin < Formula
  desc "Task Aggregator TUI for N providers"
  homepage "https://github.com/panter-dsd/tatuin"
  url "https://github.com/panter-dsd/tatuin/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "c4225a1630f7ea1b102965fbf64c06d60a71a7e940b4869b4f2705fbddf42d5f"
  license "MIT"
  revision 1
  head "https://github.com/panter-dsd/tatuin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2cb788f46f52050a567c4fc8f104c871fe80f27c0b2bfbccbf0a32d37c6dd4ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3e7264412791bc2152288cb6db44cf5ea4c2d9fa77593899efa1595d02b60302"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "27f3c233cdac58a94cd400f7a923bb752bf0ef9af59608aaeaf3987379f9fceb"
    sha256 cellar: :any,                 arm64_linux:   "c77b000b81f732cf51fc52ffa423a2c7ee8fd0e1296095d406e537b1ff36ca5e"
    sha256 cellar: :any,                 x86_64_linux:  "46fcaf41bf0cace1a43bf45e89a102e78c430177daccc3b2fdf1a9048f24e913"
  end

  depends_on "openssl@4" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4")
    ENV["OPENSSL_NO_VENDOR"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tatuin --version")

    (testpath/"tatuin/settings.toml").write <<~TOML
      [providers.test]
      type = "Tatuin"

      [states]

      [interface.task_info_panel]
      description_line_count = 3
    TOML

    output = shell_output("#{bin}/tatuin --settings-file #{testpath}/tatuin/settings.toml providers")
    assert_match "Available providers: Tatuin, Obsidian, Todoist, GitLabTODO, GitHub Issues, iCal, CalDav", output
  end
end
