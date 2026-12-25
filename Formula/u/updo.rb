class Updo < Formula
  desc "Website monitoring tool with a terminal interface"
  homepage "https://github.com/Owloops/updo"
  url "https://github.com/Owloops/updo/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "98a11d602d3345fa3bff30520ee166fae2cf6b584e8a61484f594050f3457721"
  license "MIT"
  head "https://github.com/Owloops/updo.git", branch: "main"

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
    assert_match "UPDO http://127.0.0.1:1:", output
    assert_match "status=0 (DOWN)", output
    assert_match "1 checks, 0 successful (0.0%)", output
    refute_match "127.0.0.1:2", output
  end
end
