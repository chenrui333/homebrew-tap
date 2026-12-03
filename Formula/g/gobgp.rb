class Gobgp < Formula
  desc "CLI tool for GoBGP"
  homepage "https://osrg.github.io/gobgp/"
  url "https://github.com/osrg/gobgp/archive/refs/tags/v4.12.0.tar.gz"
  sha256 "f461d12c3660130d49bcf7635ce5cf21e238c344a1f01c038b7801b37cadc96c"
  license "Apache-2.0"
  head "https://github.com/osrg/gobgp.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "400a3910d08e5b21b4d0399299b5bba008260cec0cfb92f97c09b1b840e9982a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f665d71f2a7036db38866b897efb28b7c7ac8825e179fa3c3969fa37b1dcadb3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "17959790932eda2df3d3555a3eb5029147309dcfa73c67aa5e9282c65facabae"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "42d45e8e3e1f98a12d7ba84c936526e6696bb63bf4cd512893a217724ad78712"
    sha256 cellar: :any,                 x86_64_linux:  "9c0303e7c9e145782bf068a676258a07dcc17f94b668134a51ffb601ca0be27d"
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
