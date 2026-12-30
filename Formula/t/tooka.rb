class Tooka < Formula
  desc "CLI for the Tooka engine"
  homepage "https://github.com/Benji377/tooka"
  url "https://github.com/Benji377/tooka/archive/refs/tags/v1.2.1.tar.gz"
  sha256 "5c583c1d65bef57810c8c1580c32d83c6bb471e1fdf5338730dfbe7b73e3b69b"
  license "GPL-3.0-only"
  revision 1
  head "https://github.com/Benji377/tooka.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "714105ff10b47fccea69c219c6fdca5b88e3882464411527a2b034efe8128e73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7bf570bbf5beb13a660fb309272bd43bed307437d06745acc09fb79bc74b3abf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6a5baf210b6cf5beb9c6fdd06895825687ef788f7a8f84f0736ea41e6743edb2"
    sha256 cellar: :any,                 arm64_linux:   "3a995fb51ce05fab5e6bdc70ede388476ad0be83d6020109418ff5788328f673"
    sha256 cellar: :any,                 x86_64_linux:  "68c163efccd5ad975b9925a66e4b590d67c33eed1dc18675d62ac85152b0b579"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"tooka", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tooka --version")
    assert_match "No rules found", shell_output("#{bin}/tooka list")
    assert_match "complete -F _tooka", (bash_completion/"tooka").read
    assert_match "#compdef tooka", (zsh_completion/"_tooka").read
    assert_match "complete -c tooka", (fish_completion/"tooka.fish").read
  end
end
