class GhDash < Formula
  desc "Terminal UI for GitHub"
  homepage "https://github.com/dlvhdr/gh-dash"
  url "https://github.com/dlvhdr/gh-dash/archive/refs/tags/v4.28.1.tar.gz"
  sha256 "232ce55dfa8bfa4b5c164da48ead18862cce88788df2cec9e90817b37198ce31"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fa301ddca7d0332db159f6e7f32e77825d4714c28fd4b33a776f22d0c18755e6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4d3ff742034a09aeb349067bbb5722e18abaf6b64653e06d81d645c3ecb33df3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4d3ff742034a09aeb349067bbb5722e18abaf6b64653e06d81d645c3ecb33df3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9be36ca773f8ec20d8f783e4639eec9f1c8f17f547d99e0c806c8ecb5df738fc"
    sha256 cellar: :any,                 x86_64_linux:  "b9031a671d471efd5fd1a46a5d56a519a9994d11edcb1019198c87130f22076f"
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
