class Loggo < Formula
  desc "Terminal interface for streaming structured JSON logs"
  homepage "https://github.com/aurc/loggo"
  url "https://github.com/aurc/loggo/archive/refs/tags/v0.3.26.tar.gz"
  sha256 "02f02bd35f52b5d37279e7b4ec1840b7ef7dd4dec3addef9c7e06a22276ff02a"
  license "MIT"
  head "https://github.com/aurc/loggo.git", branch: "main"

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"loggo", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/loggo version")

    system bin/"loggo", "gcp-stream", "--project", "brew-project", "--from", "5m",
                        "--filter", "severity=ERROR", "--params-save", "Brewtest"
    output = shell_output("#{bin}/loggo gcp-stream --params-list")
    assert_match 'loggo gcp-stream --params-load "brewtest"', output
    assert_match(/Project:\s+brew-project/, output)
    assert_match(/Filter:\s+severity=ERROR/, output)
  end
end
