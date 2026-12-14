class Chroncal < Formula
  desc "Terminal-first calendar, todo, and journal manager"
  homepage "https://github.com/DouglasdeMoura/chroncal"
  url "https://github.com/DouglasdeMoura/chroncal/archive/refs/tags/v0.17.8.tar.gz"
  sha256 "39a09bc7eaedd28e211a066330ede5c6bbf739bc6ee24887de6b8d11fca649e0"
  license "MIT"
  head "https://github.com/DouglasdeMoura/chroncal.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "33574815e37d68f855b56a400658b1262703c79cc1637aab6a00ef961e371698"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a7a919f0ac727fd1c4f7c3529ee9153b0ad51ab61ac949ad036fd42a3c7c616f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a7a919f0ac727fd1c4f7c3529ee9153b0ad51ab61ac949ad036fd42a3c7c616f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b543a189b87b00a0d7dc04eb5d6d6c3e920ffb1ebf845fd1dab834d7c4dbb599"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "aa3a9efc7595cf90b2bc85a2bd2ac52144f3c323081dc5839197a0dfc38efaba"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/chroncal"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chroncal version")

    ENV["CHRONCAL_DB"] = testpath/"chroncal.db"
    assert_equal "[]\n", shell_output("#{bin}/chroncal todo list --output json")
  end
end
