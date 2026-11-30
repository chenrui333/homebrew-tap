class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.1.tar.gz"
  sha256 "fcf1b351361ec6c4c1cba660f51835bcd80e15fdf23ee46668c2586a24823dc8"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2a4feb384f9a93ad12d7ab7786c84ea7e005da0b033c4e88e267e33cdde89b08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9c7203a92ea7b324ddbdc0c03b87b98d8fd1a6fd1eae140ff95f42869e875298"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d34510bd40036232426f160d98fb54d967041ee1272f832eaf3fff4ade94a3b2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "98a062218a0cab5176535b27ce612966f37b2afe8a21134a2a32020a09422564"
    sha256 cellar: :any,                 x86_64_linux:  "daa28be9a990f2e30d4feb7feca984ce7531f3e33ac916cc4b3e61b13bce27d2"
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
