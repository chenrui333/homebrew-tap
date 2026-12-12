class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.46.tar.gz"
  sha256 "9a9484681e206dc3bbf22b8e8b2ba3a414207832e972a40ad3f82246775c0690"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "829aa2c46dd579eb4279a1b0c15a6c1146787b30e310cf55813dddc46f2809e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bab81506d4ebf337f384ed3f8d10da6c6443d9acf642dfa77bfd99ef96282aa4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c24a7039b95a17a6cf3d1fb784965f7271102c9b9778863e79c77d0ddd8c74fb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "54787fab64ca40355ec0a825264d1e3ec1249871462f2d2537f9777ece8d6ff6"
    sha256 cellar: :any,                 x86_64_linux:  "ce45376a5d81ec9f219271cc284fb02d3da0e517c930f7aa2acc54e04ee6df06"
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
