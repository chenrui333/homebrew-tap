class Orla < Formula
  desc "High-performance execution engine for open-source agents"
  homepage "https://github.com/harvard-cns/orla"
  url "https://github.com/harvard-cns/orla/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "3514092a5b631b199aa6ec078cf89b95bca128de9eb1f0cbb097039392031877"
  license "MIT"
  head "https://github.com/harvard-cns/orla.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "aea8bafba2da922b409329e6295d385c0d1d09123cd66cc9d052a276aab62def"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b16830ae2469f7d3882bc5ef468fa2fb5cabd6e18a106c421787fe0afedc9a7a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0da27e2ddc260eaac57f3fdc94cdecdf759d8eeb8dc79b526a0bcf083ee089f2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1b6515bab8eb75bc6e77a43a0819e7edd20caf85d0f0147b7571ea5429b55e42"
    sha256 cellar: :any,                 x86_64_linux:  "082b99d2d6414188959a1b2abc85790b03601cd48242c69ba6c9596b0cc8ecf5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/orla"

    generate_completions_from_executable(bin/"orla", shell_parameter_format: :cobra)
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    require "open3"

    output, status = Open3.capture2e(bin/"orla", "serve", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
