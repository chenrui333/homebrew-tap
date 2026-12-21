class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.55.tar.gz"
  sha256 "9297b6071380bdbc5e7416bad85f48a3905754d07ab527b1757f7513306404ab"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c3e3d8c0b27952760abf2cf99b8e15e412364d488db379ee9de45988badb9af8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5aa3a3540fe07b71f837e5487b280900270b8584fab5b42cec6f37fb3e12fd40"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e4dd5b2e97ce29e64b3e2649c007183ee5890d7b5a087d38b45efe46fba784a9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "73e0d72802a55abcfa0b4aa65e01bb36deedc4b4353947615d48c7504687cbf1"
    sha256 cellar: :any,                 x86_64_linux:  "14ec3a9ee5e50405a36b0d890a2abffb44989ea831f97e98a2c9df9f6708cfcc"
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
