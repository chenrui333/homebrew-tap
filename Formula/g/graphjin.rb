class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.53.tar.gz"
  sha256 "9714c97a2fda118c9b0c8b225b854e2bbaea1ae23f7d66d7199c095a422742fe"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "294d1afce5ec37d601358661d17c1b4a8a94fb4e4e9ad94c82dbdaf5adf54405"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a5340672dd1eba34d34f234bd9af136d48f31936f9f24f679723afc01700b218"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "27f4e441f354405bf1f0b8633c3104f4f1063f3f57ec8d30049b7d6b29f46722"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e3260cc0ad125b18ff10345068cd3794a39cdbad4c967d71f4de1b174254c837"
    sha256 cellar: :any,                 x86_64_linux:  "5271d30ca42bcf9dfdb91acabe5997c1c6e54720a14091f0cb51a537499bde34"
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
