class GlabTui < Formula
  desc "Terminal interface for GitLab and GitHub"
  homepage "https://github.com/rcieri/glab-tui"
  url "https://github.com/rcieri/glab-tui.git",
      tag:      "v0.10.0",
      revision: "8bde09c6a7c41d2d5e192a5b2cb6703f87987e42"
  license "MIT"
  head "https://github.com/rcieri/glab-tui.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c00bd87e8ca543f6f5630931dad60397530673492ff8394cc378ab386394c81a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6f45e8389f3bf4bb82ad25eae56ad672d420a0a750abdec1fbe462c4f4f3d8f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d24ebb123a76a0e0fd4b957ed243b817aa08d258a8fa59d99f148b0b40fc6ea6"
    sha256 cellar: :any,                 arm64_linux:   "01f4cd3ecf907b38bd736cd0f2495479ebe2574e9d41f2104893931cb084de0f"
    sha256 cellar: :any,                 x86_64_linux:  "138387fa863c4cdd78bf9db9e5a9b01c66c90ecaf173d0d7030f0b62b6cc0ca4"
  end

  depends_on "rust" => :build
  depends_on "gh"
  depends_on "glab"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/glab-tui --version")
    output = shell_output("#{bin}/glab-tui repos")
    assert_match "Recent repositories:", output
    assert_match "(none)", output
  end
end
