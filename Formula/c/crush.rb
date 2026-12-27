class Crush < Formula
  desc "Glamorous AI coding agent for your favorite terminal"
  homepage "https://github.com/charmbracelet/crush"
  url "https://github.com/charmbracelet/crush/archive/refs/tags/v1.2.1.tar.gz"
  sha256 "8a4bcd9d588a8b7f2919e2c4600c9c17589f73f16e915337fc3367fd1f8e6040"
  # license "FSL-1.1-MIT"
  head "https://github.com/charmbracelet/crush.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9fd0660b2a965accef2bcb13f8cc156586aa8daedba915b8729684f3caee0f2b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "36bd5aeea4846b7d7eafcca9a90d156e9ef80a6fa1f1c56c8d15586e14c6f617"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "43de870b91a016298641f086518c4828085f4eb365720dcbabf89446b0f1ae86"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c1fadf33798d9cbae172a51d183dd69e2c27cb77b8762ebbf7da89a73d89b292"
    sha256 cellar: :any,                 x86_64_linux:  "ef004853dd3b4e17585744fd9905372f007e47dbe3f99a9d3edd62824972bb4a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/charmbracelet/crush/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"crush", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/crush --version")

    output = shell_output("#{bin}/crush run 'Explain the use of context in Go' 2>&1", 1)
    assert_match "No providers configured", output
  end
end
