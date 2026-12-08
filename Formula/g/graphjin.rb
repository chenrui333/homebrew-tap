class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.12.tar.gz"
  sha256 "69b07da416f27443bfb063b6db3fc9c14859dbaf4bb4d14008e4ff2ad7044449"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "47f96bf028b3977fe15d35d99cb2d770c8c9680857504334e44c8786cf0e9a4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b44380a0ba05a126791197444c681374019f2d4b5afaf16a082ea81674d4cce7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "15692b600268ff23e3710f5b8cacf5f89ab290633794051a69c966980712a606"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "58e82aea559c8f9ea96e8a4d090fe3fd9108d5b6c79d9aa66d1afbb307daa45e"
    sha256 cellar: :any,                 x86_64_linux:  "fbe2703a003e2ec8e308a56e4f43bf635c43442a3e4135afc7afd4b98fd36e55"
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
