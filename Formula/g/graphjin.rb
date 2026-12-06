class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.6.tar.gz"
  sha256 "760f05989cdb934f252cac97f7ccbe49f9f489da6a3f864b62b7c68df273e747"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a20de4da2b57f3689d94bc27958b7a57e3cf160ef06e3dc1b5280b62beba563a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d205c60c5289bcfec1fc03696f4b32569f0d50916cc0cb765bdc044a0ca2db47"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d0a93276e42ba6ba3efb91bd02fa3b03cc8bcec178e096f84d12a37ad570758f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "061d91bfad4e3e0e193d345052b6e2150df5b433b8280e36d96ea0e8d6d79ff8"
    sha256 cellar: :any,                 x86_64_linux:  "074a57dd835807390a1a583fba7f449e25a8d15c0a721effec64e414c8e333df"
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
