class GhDash < Formula
  desc "Terminal UI for GitHub"
  homepage "https://github.com/dlvhdr/gh-dash"
  url "https://github.com/dlvhdr/gh-dash/archive/refs/tags/v4.28.1.tar.gz"
  sha256 "232ce55dfa8bfa4b5c164da48ead18862cce88788df2cec9e90817b37198ce31"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "86a25860ef5898caf86eb282bf76f017bad0e2f600fb92e971e09e3ea1243589"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b012f6842d05c85df5711df0482523500a0b919b25677689b8fe4239714a2e6a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b012f6842d05c85df5711df0482523500a0b919b25677689b8fe4239714a2e6a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "754aa4866ae0d7f1567ae693cca8504067de07dbf7a5ef5e56bc481c39ead601"
    sha256 cellar: :any,                 x86_64_linux:  "fb1cfd958aad23646410aefc2a81d0515ddf85234ea21adf9ce27da6155aabe2"
  end

  depends_on "go" => :build
  depends_on "gh"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s
      -w
      -X github.com/dlvhdr/gh-dash/v4/cmd.Version=#{version}
      -X github.com/dlvhdr/gh-dash/v4/cmd.Commit=Homebrew
      -X github.com/dlvhdr/gh-dash/v4/cmd.Date=unknown
      -X github.com/dlvhdr/gh-dash/v4/cmd.BuiltBy=Homebrew
    ]

    system "go", "build", *std_go_args(ldflags:, output: bin/"gh-dash")
  end

  test do
    output = shell_output("#{bin}/gh-dash one two 2>&1", 1)
    assert_match "Accepts at most 1 arg(s)", output
    assert_match version.to_s, shell_output("#{bin}/gh-dash --version")
  end
end
