class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.52.tar.gz"
  sha256 "cda2d2ce390794e47d129ddcaf4203469420261ccf3346ffb64a7bb13c4995a1"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "36d2b307375ef04c71edd5d3197cba407b3276db50794a24108d594e8983ef05"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "46787dc53f408f4608630b54db42b7726949b8d8755aeca639854a667d99ba9a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "13f5a0fd13b417283c00c2051910bbead266f0dd8f387c6dabc1fb7232e917e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c11df82e1988d240e2d3fde712dc41c6e07fb0d2b78b80bb8978fed941c3b6b0"
    sha256 cellar: :any,                 x86_64_linux:  "78e70c4bf731a4bf883985064ee73947e8d9df41f53a3d77a128239bb8ffb67d"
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
