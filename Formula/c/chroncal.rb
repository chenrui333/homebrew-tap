class Chroncal < Formula
  desc "Terminal-first calendar, todo, and journal manager"
  homepage "https://github.com/DouglasdeMoura/chroncal"
  url "https://github.com/DouglasdeMoura/chroncal/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "ea3ee9c39e315643714a2accaaf25c8a6454bc5bc7d1eec5c29a5f9c32d143fc"
  license "MIT"
  head "https://github.com/DouglasdeMoura/chroncal.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6f2e9f87f7a923f48b7e84cb9bd77288440817068d05bddd2e8e72ee1ab43643"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1a7f55a07151ca3565e54303c77489d85696d50050648604c594cc6775e0fbe5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1a7f55a07151ca3565e54303c77489d85696d50050648604c594cc6775e0fbe5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b0ad5aa6755e2c3ed172d7b0e64d2ea2a01a098e78860d980debc4545b9039f3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "983d61ab8a567b13be7064eb8988d24f78c56cb6ee5336313aff9aee34e77863"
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
