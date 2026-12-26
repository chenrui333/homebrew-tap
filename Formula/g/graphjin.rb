class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.66.tar.gz"
  sha256 "d92e0a90bf9fd897900f277195ef923ae776e258af34e08d40657e1c418576d7"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0a94f549d327c35cb6428941c565bbab61fca78ce0f8c6e90781883382f23c1a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a21ce8d951bb2d0f07d9d1645bc3fe7336ae8595ee3b830898bc2aa450d6124b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "86424eb51ff28cb4aaa7e15648c4f91d1e82094def882ce023cfe9145000d777"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6a79985170cbe08277cfd01702e88955e351fc745f895075e4a3f34902dca1f1"
    sha256 cellar: :any,                 x86_64_linux:  "c908f83894be10f280daf7e5618796f9343f0689f54efdc501949523c3e30ae6"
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
