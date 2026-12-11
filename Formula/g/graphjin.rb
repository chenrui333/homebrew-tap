class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.36.tar.gz"
  sha256 "49da84e6dea282769b4f644546cb4a2e187a904d0673ed15c0bf6f9519283249"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8c27eec7cf926549a211b03da52e38d0078b4ccadfb88be52ef74ef7401c56ba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a177ac4c3768e24c0efacfe2d728232ae6dd573397803a55b219b9fdf81717dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cee6090ada063732824ab371aec0d34fd00654b4c91515642904e0c5baf8ef91"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6ac5530798a0146e2f6a9a1b4dabb9d3e90082776aefcd949b2f5136b537b435"
    sha256 cellar: :any,                 x86_64_linux:  "738bddfa46a9c25d28cba35d337f5824fc8fe164560e380204e637277d3b4ca0"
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
