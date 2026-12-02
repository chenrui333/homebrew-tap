class Trdl < Formula
  desc "Deliver software updates securely from a trusted TUF repository"
  homepage "https://trdl.dev/"
  url "https://github.com/werf/trdl/archive/refs/tags/v0.14.2.tar.gz"
  sha256 "14731357d363d7a6ee57899fdb9291145f2a782787528b7a7c86d4c73960df06"
  license "Apache-2.0"
  head "https://github.com/werf/trdl.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "04f2ca11e40ff827dd92d9d2e2649a0f59b07b4d3e3f53f1fbb0baae3a8171a5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e32e21c4936700d802c9e7a825daa78a4ca28836d0a3a4e99b75adcaaa4b33d3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e32e21c4936700d802c9e7a825daa78a4ca28836d0a3a4e99b75adcaaa4b33d3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b4d780c8802a4817b1ddd563d63230acf4a37f59d34855357f232df7528a2cf5"
    sha256 cellar: :any,                 x86_64_linux:  "126a09d273e05b9fb3ca551eb1da005060febc020b0181b2639156e5b2030649"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "client" do
      system "go", "mod", "download"
    end
  end

  def install
    ldflags = "-X github.com/werf/trdl/client/pkg/trdl.Version=#{version}"
    cd "client" do
      system "go", "build", *std_go_args(ldflags:), "./cmd/trdl"
    end
  end

  test do
    ENV["TRDL_DEBUG"] = "true"
    ENV["TRDL_HOME_DIR"] = testpath.to_s

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output = shell_output("#{bin}/trdl list")
    assert_match "Name", output
    assert_match "Default Channel", output
  end
end
