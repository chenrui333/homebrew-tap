class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.12.tar.gz"
  sha256 "69b07da416f27443bfb063b6db3fc9c14859dbaf4bb4d14008e4ff2ad7044449"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7903fadd6e3eae4a61ebe828812f89c17e6af20517aa82a1c7137f885ccc36fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3ac7be352c59564cd954493247a47d8f5e07d8659643ea5193ec352ce8f0ef5d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3d3bb8fea6013f435cebeb6d755f4c6129dd755f3dc086d77a75ab1f0693f7bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c8144f4bffa8224a3124f6c7d1356b748911f62a8cdde4478df704d999cf5063"
    sha256 cellar: :any,                 x86_64_linux:  "6b099b88898a101deec6a8bfcfd6bc1aa23366ee54e1d0e7e302985f7f490ead"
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
