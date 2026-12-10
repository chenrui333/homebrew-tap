class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.29.tar.gz"
  sha256 "7a56a6f063af5d5a2f0db3bf3ab68020f31b1289ebb9931098cec7c533f301d1"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "255514660e0ebc16decdec0f9da17bae01d240351c7bd7e9ce4bd86e1f0c923e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cdca2863a2a31dcaa65404e547e1ecf531e97892732dc1ec63f7311522cd960b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "59ebb899b5407e6353599f0c1c6f86aae7292c93d72048843005971109ad65d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "54be294d311ea4524951b343387c875181ee7ca075265052584844fe1358a92e"
    sha256 cellar: :any,                 x86_64_linux:  "c5ff4fcf6ff9a817abddaab0213d42d27aeb1ad2de74568598165407776403d0"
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
