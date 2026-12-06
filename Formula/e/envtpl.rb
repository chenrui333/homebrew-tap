class Envtpl < Formula
  desc "Render Go templates on the command-line with shell environment variables"
  homepage "https://github.com/chenrui333/envtpl"
  url "https://github.com/chenrui333/envtpl/archive/refs/tags/v2.0.8.tar.gz"
  sha256 "f20e7b28e21d3bfb587b2f03328e39f8c9440b7e8d3224c41c8ac8277a4148de"
  license "MIT"
  head "https://github.com/chenrui333/envtpl.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "06f33625a06ed0511acc3887b8ac81420961eaaac27a48e4f7453d6fa6be57bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "162d8081df6baa9c3571b4fbbe561632cc2a834d0df4d9ddd374f5394e759593"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "162d8081df6baa9c3571b4fbbe561632cc2a834d0df4d9ddd374f5394e759593"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0187a69e5dfacbc0f14060f8b6120b8afd918f392a379df72457f12289783de0"
    sha256 cellar: :any,                 x86_64_linux:  "4c47ad2bef0fdd56bed0c8c1738d182956c2b02404e464c6f0701c1808232390"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # https://goreleaser.com/customization/builds/go/
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/envtpl"
  end

  test do
    system bin/"envtpl", "--version"

    # test envtpl with a template file
    (testpath/"test.tmpl").write <<~EOS
      Hello, {{ .ENV_NAME }}!
    EOS
    assert_match "Hello, Homebrew!", shell_output("ENV_NAME=Homebrew #{bin}/envtpl test.tmpl")
  end
end
