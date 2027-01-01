class TttEditor < Formula
  desc "Terminal editor with LSP and Git integration"
  homepage "https://github.com/eugenioenko/ttt"
  url "https://github.com/eugenioenko/ttt/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "63f389f90bcc0c823ed7cefea04a8eaf91fb7ac92b9c800147d2dc3299be4d9d"
  license "MIT"
  head "https://github.com/eugenioenko/ttt.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "341ff18faf03d0b86803e6f25cb12c08b0e98754a7958ec4bdee07f7a386db69"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a4cccc97e4814d083c2f9ef36066dabb96cf9bb67dd2b4bd02c5cd82db7a350f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a4cccc97e4814d083c2f9ef36066dabb96cf9bb67dd2b4bd02c5cd82db7a350f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6eee8b0e2e8980a84e3d28ec1b14d324fba57931bae03a22755a5efe5a9c71ed"
    sha256 cellar: :any,                 x86_64_linux:  "296f5fb92946c3219938da64d7d3734523f6ce558ed4bceaf9d8193bc52cca17"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"ttt", ldflags: "-X main.version=#{version}"), "./cmd/ttt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ttt --version")
    (testpath/"input.txt").write("homebrew\n")
    system bin/"ttt", testpath/"input.txt", "--exec",
           "wait-for homebrew; screenshot #{testpath}/screen.txt; quit"
    assert_match "homebrew", (testpath/"screen.txt").read
  end
end
