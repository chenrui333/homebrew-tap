class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.2.tar.gz"
  sha256 "51f2d5d531a265ae8def66694b4cc7bdc87131f7b4397e3efffd24690029aedf"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7159123ad42ff5ecf77b7d1036a88777950146f36d975bea03192937acff4c4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "faa64d34709d9f427486fb5d03da4a0d880bb441120f524bef03b20d5d7523e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "06b9fe0b346751d46fbf2056f1678bd17ac307dd48294e1c412ba51dc317736f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8a575b4391c59912ee73a3a03cc6898204a692e65efd641bde497f5ea3ed3f8e"
    sha256 cellar: :any,                 x86_64_linux:  "53eebd2d9e515d3682d2046278eb7d10bcdde3fcca47d52e02b16cbef14f7c11"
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
