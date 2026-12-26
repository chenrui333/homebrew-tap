class Loggo < Formula
  desc "Terminal interface for streaming structured JSON logs"
  homepage "https://github.com/aurc/loggo"
  url "https://github.com/aurc/loggo/archive/refs/tags/v0.3.26.tar.gz"
  sha256 "02f02bd35f52b5d37279e7b4ec1840b7ef7dd4dec3addef9c7e06a22276ff02a"
  license "MIT"
  head "https://github.com/aurc/loggo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "29737810ec4b0a22787325924b159a362f985c924b8e543b40d9fce77baba0d1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fe0186d99a60745111878652c615fd8ffbde7eef477d61e0d27619dfd3efea98"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "fe0186d99a60745111878652c615fd8ffbde7eef477d61e0d27619dfd3efea98"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c844c74f906cbe8171d82700bc996e6b99b1aaa4c130311728b35ac5fd3b055e"
    sha256 cellar: :any,                 x86_64_linux:  "2f1f50740f8fb41dc552466bff7c94f4be67198e34e9ec4c568dca24bb432384"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"loggo", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/loggo version")

    system bin/"loggo", "gcp-stream", "--project", "brew-project", "--from", "5m",
                        "--filter", "severity=ERROR", "--params-save", "Brewtest"
    output = shell_output("#{bin}/loggo gcp-stream --params-list")
    assert_match 'loggo gcp-stream --params-load "brewtest"', output
    assert_match(/Project:\s+brew-project/, output)
    assert_match(/Filter:\s+severity=ERROR/, output)
  end
end
