class Ttyper < Formula
  desc "Terminal-based typing test"
  homepage "https://github.com/max-niederman/ttyper"
  url "https://github.com/max-niederman/ttyper/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "f7e4ff2f803483b17f35aa0c02977326a0546a95f5b465b4dd34ff17e45b4021"
  license "MIT"
  head "https://github.com/max-niederman/ttyper.git", branch: "main"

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
