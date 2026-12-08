class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.14.tar.gz"
  sha256 "3a6d80dbafc37c2e13bdd25ac50aa1109248a5f4ec9cdd78c5163f48b885a10c"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9a991d2beb10339b1957e1511f94651f67c4e4e650817a7ccc07cde19521e09c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f159873ca669c15f05aa908bc57870a6bd657e86247b54c7aee877c32ab6e98e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0ac424c265bc44fd4599672cd0038c9e86c0a75582be6f9477642dbae1fa9d50"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "23b8e84e6454e34d48de76d49e5bc73da68f1366ffd7e7612e0fdedcc96657cd"
    sha256 cellar: :any,                 x86_64_linux:  "ae8932892430e14e089ab37aeb87537bae1cd37f3a948a94afcfdc9802bbcd67"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "cmd" do
      system "go", "mod", "download"
    end
  end

  def install
    ldflags = %W[
      -s -w
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
      -X github.com/dosco/graphjin/serv/v3.version=#{version}
    ]

    cd "cmd" do
      system "go", "build", *std_go_args(ldflags:)
    end

    generate_completions_from_executable(bin/"graphjin", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/graphjin version")

    system bin/"graphjin", "serve", "new", "myapp"
    assert_path_exists testpath/"myapp"
    assert_match "app_name: \"Myapp Development\"", (testpath/"myapp/dev.yml").read
  end
end
