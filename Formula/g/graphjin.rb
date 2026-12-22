class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.58.tar.gz"
  sha256 "7df353ccbd7dd73f75ba8fa6e68e87102d01c76bde4769d10fb1bb7df7c8cb8a"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "73d808e35b51298b015d104c6bb0169097548046244dfad6e388a3e5c5473267"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5004e93a65e8aeb795f166c15472b282f5488c0be362f2369f7343afd1a5249a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "7ef2bbbbe6d2799552b024d9c1a92b6ceb4f14dad74da27036e755e58e4a7dba"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "99285a8575d800ef90e530bf04ada8c2e619f113957f1181eaeead87774322ce"
    sha256 cellar: :any,                 x86_64_linux:  "07f0b2623192158240b376dea5af68322219903ca135c9b4aedc013279b811f7"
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
