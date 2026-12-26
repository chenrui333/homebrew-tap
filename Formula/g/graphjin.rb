class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.66.tar.gz"
  sha256 "d92e0a90bf9fd897900f277195ef923ae776e258af34e08d40657e1c418576d7"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "755bcb9b6940c22bbcdcfb0c0e10b85714e3f293fce38abad073ec2dd857fe88"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ce9d1ad96f4776dda4cefed0b7b79c4960012107358313f4d4da2c6a8a0ad258"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "318e709d532f5a3d45fa3965470689895e59cf101afad46033985c0db1cc5afd"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f900602588126ee3cc32496df604584a702fe68ab19087117e86c6415333af98"
    sha256 cellar: :any,                 x86_64_linux:  "c2fe5ae1cdfca29800a8eaf2ba50ba4ea3bb00963436952b1421407192a85950"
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
