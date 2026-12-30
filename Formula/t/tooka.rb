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
    manifest_sha256 "49ed60d759f18280ceae30bc06a676b2b0c9e04f80a3c1c1c3f06f7dc019c6da"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "19a3aae98559e61b4c17984f28e984d6895df5d22a670f5fb10b5117e8a7344d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8299d6d10b620777e8df1d92efdc2f66d2d444112df1b1efcd530949f65cb216"
    sha256 cellar: :any,                 arm64_linux:   "14d63ce1bba65b908d0303d44331b36a3b4f17ac565eee320ac8c53d90a749b8"
    sha256 cellar: :any,                 x86_64_linux:  "1d735538e800d9f43ebb3c877e09cf1df85199523b5a1ff39c2dd19120a9b35f"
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
