class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.36.tar.gz"
  sha256 "49da84e6dea282769b4f644546cb4a2e187a904d0673ed15c0bf6f9519283249"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "100c1abd3dc15cdbe9026917a32b0a292ec07316936449e4577b5a6b9e026716"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5274dcd1be906db4afa92ec02f5cb9c718e8b6641178a5e6b584c544036de6bc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7e287f7349aabe4c28f78e3c5cd647f9f8d918f0a273dc7795127f9d1e70381c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "7b996abb6160b285965cb2f36dc2c4dbc324dba45f69f0626e26c84808ebb313"
    sha256 cellar: :any,                 x86_64_linux:  "e35977607bdf2551ab02f295df43fd8b93e7498b4f53164e9632c9217c3aefc0"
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
