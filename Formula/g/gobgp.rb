class Gobgp < Formula
  desc "CLI tool for GoBGP"
  homepage "https://osrg.github.io/gobgp/"
  url "https://github.com/osrg/gobgp/archive/refs/tags/v4.13.0.tar.gz"
  sha256 "151d2858bace6354dc3c27dfd2ef00e252dfc559cfd0459f4ee7459cfa5db0d5"
  license "Apache-2.0"
  head "https://github.com/osrg/gobgp.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b8e2a3a88ec440d4721f369df027f3c06fa65b129ad6cc6341ee02e05e5ee5f3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "61632a75b3a2969ee62f58c55daddcd988c45c3e1110741acaff070ca4b101f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "88fd108d19fc2c6ba348c39d251173ea3c4a80197ee2d475b95301b88199f17e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d6274b3dec05774efde3d65f0e15eb8697f5af60d866b31e0de6e239b9b4f511"
    sha256 cellar: :any,                 x86_64_linux:  "1184882022ce8483ed13e4917c77a37bdce3e931594036656531d663a9bc7f63"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/gobgp"

    # `context deadline exceeded` error when generating completions
    # generate_completions_from_executable(bin/"gobgp", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gobgp --version")
    assert_match(/connect: (?:connection refused|permission denied|operation not permitted)/i,
                 shell_output("#{bin}/gobgp neighbor 2>&1", 1))
  end
end
