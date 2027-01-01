class Hulak < Formula
  desc "Lightweight file-based API client with encrypted secrets store"
  homepage "https://github.com/xaaha/hulak"
  url "https://github.com/xaaha/hulak/archive/refs/tags/v0.4.01.tar.gz"
  sha256 "39ee584268440e68a4e3c1638e4aed577c69e062a66d09177456f20f8d1d0534"
  license "MIT"
  head "https://github.com/xaaha/hulak.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "74c5ff1865ca741abd1852baaf702c400d8aefc2a98b976062f6bc955687ea9d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ca1a8601b9347b91f4a28c2e1b7938e6ca950060553cd039a4072e2e16738ab4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ca1a8601b9347b91f4a28c2e1b7938e6ca950060553cd039a4072e2e16738ab4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9a0ceb112e58dea35e1de1880214758d43a764fd298615473b6fbc7550c45bf1"
    sha256 cellar: :any,                 x86_64_linux:  "cc88cf93c21a7c8b10e221f259f3cd5d99265dacedf93deb2719da6352b252a6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/xaaha/hulak/pkg/userFlags.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hulak version")
    assert_match "Initialize a hulak project", shell_output("#{bin}/hulak help")

    system bin/"hulak", "init", "classic"
    assert_path_exists testpath/"env/global.env"
    assert_match "env/", (testpath/".gitignore").read
  end
end
