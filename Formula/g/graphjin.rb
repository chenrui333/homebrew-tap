class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.58.tar.gz"
  sha256 "7df353ccbd7dd73f75ba8fa6e68e87102d01c76bde4769d10fb1bb7df7c8cb8a"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "fc0386654347e425710e131ab5d925443d903325362bdc01b8f0d72eb7c297c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "07e18cc9bf6737a197a014d7dff41ff18a94757d11803ce2ea35b1bd3159b955"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c9ea9691808f6a36f6c707bd83ddd59612b3bc47b11e3e327f09f5db7e2df6a1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "70aae96151d87b09645fdf30811646d5baff9bc8f3982cbecc9707d8b11de043"
    sha256 cellar: :any,                 x86_64_linux:  "884549a86831e84f2ed989992978567d124292d785cdbfca0ad4a053d5a3b003"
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
