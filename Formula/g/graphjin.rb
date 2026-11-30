class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.1.tar.gz"
  sha256 "fcf1b351361ec6c4c1cba660f51835bcd80e15fdf23ee46668c2586a24823dc8"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8187831679df42f7a56befa85f7d3fcce550b4c457b1837ef07f6e6ef06571a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6e232d8a4d4cd85f635f57213e89eadc3526e5be9ed03a5be79f3edd349c6417"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7555ffc6577ce7b71e4115dc4357251d29580d76a5e2017dd5795e1a19d506f1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8e1873f50e6d55c97ebf0bcd1d5641fcafebf6ee945baa62a98e89612b744853"
    sha256 cellar: :any,                 x86_64_linux:  "d51bb9501a989b0d50582aadb361be787b2e77d004097d9daa4e92353a6cc99a"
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
