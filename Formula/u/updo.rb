class Updo < Formula
  desc "Website monitoring tool with a terminal interface"
  homepage "https://github.com/Owloops/updo"
  url "https://github.com/Owloops/updo/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "e5733e9095f97f53fa8200d4905f5b5989d343b58c0ffefa7180f9c56edc9c06"
  license "MIT"
  head "https://github.com/Owloops/updo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "8652be80d949b043d7f137b81e7037ee400ba2c44e5b1c6853ac2770603b2f26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "ba7f76a705e148cc48fd4b14cb0188231bddca36406f7c01418f98629e512f19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ba7f76a705e148cc48fd4b14cb0188231bddca36406f7c01418f98629e512f19"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "ccace072d348641fb0b007835284f9775a12ebb64d99d7f4439bc75ca06b4099"
    sha256 cellar: :any,                 x86_64_linux:  "dd443cf68fa7b13f798d69bb670da2ab0e86bc68a27717691558b35cd214ba64"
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
