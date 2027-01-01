class Updo < Formula
  desc "Website monitoring tool with a terminal interface"
  homepage "https://github.com/Owloops/updo"
  url "https://github.com/Owloops/updo/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "e5733e9095f97f53fa8200d4905f5b5989d343b58c0ffefa7180f9c56edc9c06"
  license "MIT"
  head "https://github.com/Owloops/updo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2d925a93aab8b957f65e21575d1d902a9fc4cdd4dc43f64fc725b0226ad9ecf2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3c9ea15c06665bc0a6a72f2edbaf76c8e5957b412614544900c0aa2d5f284c10"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3c9ea15c06665bc0a6a72f2edbaf76c8e5957b412614544900c0aa2d5f284c10"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "18d0b17a92152bca137eb38a8bd37bacd7f0af12b2a35606c2fe68dd88f932c8"
    sha256 cellar: :any,                 x86_64_linux:  "bb5312e9051aa8128d038020e5911f1bd408b2878c8b5a8962ddfabe140d5e0e"
  end

  depends_on "go" => :build

  uses_from_macos "zip" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    cd "lambda" do
      system "go", "mod", "download"
    end
  end

  def install
    # Rebuild the Lambda function that `updo aws deploy` uploads instead of
    # embedding the prebuilt archive from the source tree.
    rm "aws/bootstrap.zip"
    system "make", "build-lambda"
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"updo", shell_parameter_format: :cobra)
  end

  test do
    assert_match "updo version #{version}", shell_output("#{bin}/updo --version")

    (testpath/"updo.toml").write <<~TOML
      [global]
      count = 1
      timeout = 2
      receive_alert = false

      [[targets]]
      name = "Local"
      url = "http://127.0.0.1:1"

      [[targets]]
      name = "Skipped"
      url = "http://127.0.0.1:2"
    TOML

    output = shell_output("#{bin}/updo monitor --simple --config updo.toml --skip Skipped", 1)
    assert_match "updo http://127.0.0.1:1\n", output
    assert_match(/^down seq=1 time=\d+ms status=0 uptime=0\.0%$/, output)
    assert_match "1 checks, 0 successful (0.0%)", output
    refute_match "127.0.0.1:2", output
  end
end
