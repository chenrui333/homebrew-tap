class Chroncal < Formula
  desc "Terminal-first calendar, todo, and journal manager"
  homepage "https://github.com/DouglasdeMoura/chroncal"
  url "https://github.com/DouglasdeMoura/chroncal/archive/refs/tags/v0.17.7.tar.gz"
  sha256 "28b7d29b33c1ec7a594778d68a858c84e4f38a0a7969639468b718534744967d"
  license "MIT"
  head "https://github.com/DouglasdeMoura/chroncal.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d8fea194ff4d99a0524d29db277f882560d1dc5eb06cbb943f4c69d98185440e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "46b17d909a07ae4f3b96dea856b2a8c5b5d8d374eafd373cd3cc1acdb743b9f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "46b17d909a07ae4f3b96dea856b2a8c5b5d8d374eafd373cd3cc1acdb743b9f2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "21932bc8c4dac7e281f0b707a3b278472fa681d38cf3dd79f0d14c915d1a9c9f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "20c69d79ba6004829b82786ba0ca1c77de9b31fae4d4d695e1e980aa565a699a"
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
