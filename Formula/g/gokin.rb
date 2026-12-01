class Gokin < Formula
  desc "AI-powered CLI assistant for code"
  homepage "https://gokin.ginkida.dev"
  url "https://github.com/ginkida/gokin/archive/refs/tags/v0.104.1.tar.gz"
  sha256 "5d3571acead439456b122f2742522c0d48cc3bf4c9955e0e2a2f3ad76159e767"
  license "MIT"
  head "https://github.com/ginkida/gokin.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fe3a72d9257a37cf75b4dfdd52bf78fcc914237179933e9da30920f78c69d068"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e29ae1781a56756afa1aaf8a036c9cabe0883c94ea121b00cf1418a74d87c2e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "47941495bf15939052338c7c376c3036295d5add52a4cb5e1bf227a02823742a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "47ec108ffbca8c6d36326adefbd395ea86eb88d67419ce4cec49303b67e7b188"
    sha256 cellar: :any,                 x86_64_linux:  "08c754d5fd423f1d9f4179bea75579798c1be66a360d2dc63213f1cd79eabea7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/gokin"

    generate_completions_from_executable(bin/"gokin", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gokin version")
    assert_match "API key not configured", shell_output("#{bin}/gokin doctor")
  end
end
