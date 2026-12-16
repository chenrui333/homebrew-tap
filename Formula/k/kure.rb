class Kure < Formula
  desc "CLI password manager with sessions"
  homepage "https://github.com/GGP1/kure"
  url "https://github.com/GGP1/kure/archive/refs/tags/v1.3.1.tar.gz"
  sha256 "328187c550dddfbdaa7a2c74f838fef5c9bf31303b46d58ac3139f949de91924"
  license "Apache-2.0"
  head "https://github.com/GGP1/kure.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8596456bcf608cec8779f5ca6bb8e85425817daee48837c1446bf6cf6d6ce189"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5ee75db1e3f79d93055564346fa29e2c457ef1af5be5ad5ee02fcebedcf80555"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5ee75db1e3f79d93055564346fa29e2c457ef1af5be5ad5ee02fcebedcf80555"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "aa407c1be1b16cc107ee004f072078e4be50bf12bc938b0a8396c10cbbf84976"
    sha256 cellar: :any,                 x86_64_linux:  "f947f142c946ab4b3094bfbec36ca7102e5dac05b0926a8036252ab99fd07ecf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    system bin/"kure", "--version"
    assert_match "Password:", shell_output("#{bin}/kure gen -l 20")
  end
end
