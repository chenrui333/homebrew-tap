class Octoscope < Formula
  desc "Terminal dashboard for your GitHub account"
  homepage "https://github.com/gfazioli/octoscope"
  url "https://github.com/gfazioli/octoscope/archive/refs/tags/v0.42.0.tar.gz"
  sha256 "21018d31b521aefb3ab9082da3e2d03022cbc91739b6ca45399d69fb59aee505"
  license "MIT"
  head "https://github.com/gfazioli/octoscope.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "13742bf5ccc90061120b8df81dee6bdd268d15beacfdb3d222190e132b1ce02f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1393c02da76e8315cc6522f2f17bcd03d5f591cd3c85c22a0c0337ebbe119d3c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1393c02da76e8315cc6522f2f17bcd03d5f591cd3c85c22a0c0337ebbe119d3c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "aa6f256bd6bac157bf85103bdb40fd82b95eda1984905bc018e258b84abc59f5"
    sha256 cellar: :any,                 x86_64_linux:  "229b036dd8bfe944dcc5dda797ead9126eded25dba1ad59caea1e773b406473d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/octoscope --version 2>&1")

    output = shell_output("#{bin}/octoscope --theme invalid 2>&1", 2)
    assert_match 'unknown theme "invalid"', output

    ENV["NO_COLOR"] = "1"
    assert_match(/Available themes:.*high-contrast.*phosphor/m, shell_output("#{bin}/octoscope --theme list"))
  end
end
