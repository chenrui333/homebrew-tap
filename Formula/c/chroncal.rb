class Chroncal < Formula
  desc "Terminal-first calendar, todo, and journal manager"
  homepage "https://github.com/DouglasdeMoura/chroncal"
  url "https://github.com/DouglasdeMoura/chroncal/archive/refs/tags/v0.18.1.tar.gz"
  sha256 "9fa5efaab716ded108a98e456b7506d596a720c9a609d5c2c3ecec104fd5ebb1"
  license "MIT"
  head "https://github.com/DouglasdeMoura/chroncal.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3ad48d80321a7c3172fb4e64f790bb20b327a7237c854773271930b5199f55e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "42f55f178945efcd0962d775eadbc292e175679a32ddb15cdc036394b7644f14"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "42f55f178945efcd0962d775eadbc292e175679a32ddb15cdc036394b7644f14"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "cdc8a2cc8114806ca491ac30ce172daf204e98710054b2d05878b174773531ed"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "3d022cb28ae4e12e256fad309d7ed721beda4b60c2610ae7d0b3c502aa1f6900"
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
