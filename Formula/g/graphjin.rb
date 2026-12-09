class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.27.tar.gz"
  sha256 "099760d9362a99055237b780c35d7f15db5db55c86ff38d56e7859f2e0870f35"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "82e87b74abcbfadc3742432c7952c49c367129f9f99f91953443a6f714054d30"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9e979e806c1c0e28b8e4cb0225a45360714f1066f74c3fba2a41590c71f5c7fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b224482364385f00f600cf3e8859951f9795349cd04c744f9d15707cb4055efa"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "2d4e4d6efcc68a0e714ad80b792ddcfcf0792d56999952acc66eb36020a282c9"
    sha256 cellar: :any,                 x86_64_linux:  "141ebef3dbe9a8f6083b64e478b0f5217d30481eb6f024012633548413cfb0c6"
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
