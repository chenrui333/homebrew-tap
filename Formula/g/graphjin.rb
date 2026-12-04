class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.5.tar.gz"
  sha256 "05f6c30afd1893d83175896836c3bc9aca83e81a8bab2caa6cb989bc1c164361"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "75c3790268b8315a95acf583c6cbf30d5e5bea339091a6b0b3d7c418c0300361"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4787c65816ad73fda643c1e400b83af93118428c3e771b72103080ddbaf9643a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "34dc071fede130f4a53dc4f20c924ae2c7eadf8f8f0688316c1aba658b23a8e3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "94034fa151b1148e0637d1598de13adebb1c918d85e2523f8223bcab81b91c74"
    sha256 cellar: :any,                 x86_64_linux:  "9998b973923d8354f02e5932b4fffeb56958433804950ea255e921a402fb5f4d"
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
