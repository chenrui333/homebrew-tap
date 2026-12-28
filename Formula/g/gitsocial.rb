class Gitsocial < Formula
  desc "Git-native cross-forge collaboration platform"
  homepage "https://github.com/gitsocial-org/gitsocial"
  url "https://github.com/gitsocial-org/gitsocial/archive/refs/tags/v0.33.0.tar.gz"
  sha256 "3474a4c47e87fad7bdae22fed0ca478b7bf85d9756bdd33cdb25083db735f52a"
  license "MIT"
  head "https://github.com/gitsocial-org/gitsocial.git", branch: "main"

  # Upstream also has tags such as `pre-website-s3-cleanup`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bb76a1b4157921b432fba4129ae669b6c32076eab3fb4e2458338f93d5e026f8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "33a6fd72b9c12efce02703b32a33261ff1ca315da1fbc890ca446c4326da698a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "33a6fd72b9c12efce02703b32a33261ff1ca315da1fbc890ca446c4326da698a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "85b7a7a0ac0d4e44f15650343e0a6371a865cb39b71151dca83c08cf14dea70e"
    sha256 cellar: :any,                 x86_64_linux:  "b6cc9627d10081db1aff1d4cdd519ec2027a7a5e6e128cc6e459e4ad97e43c67"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cli/gitsocial"

    generate_completions_from_executable(bin/"gitsocial", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gitsocial --version 2>&1")
  end
end
