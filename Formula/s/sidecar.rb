class Sidecar < Formula
  desc "Terminal UI for diffs, file trees, conversation history, and tasks"
  homepage "https://github.com/marcus/sidecar"
  url "https://github.com/marcus/sidecar/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "aa66fb601e3b31db9db4af900e249713cc37fe9e6e132dbe78de2637fbd04267"
  license "MIT"
  head "https://github.com/marcus/sidecar.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0c8da7153ce6f15ccb1b51e656197e10761d2d2564416b4f1d8de2af558e4072"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "863cdd9a281a874606e6704c5d910621ca220f926fafbe7d7018ce809d0cd6e7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bd8068503122bccf91853c48c3bbffd7ca0c92d6bfd0baa661cb9619df6de347"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "55fbd11e15a15d21cae1c778617ab2e65794296af2e0262bc6bfb71c9472c002"
    sha256 cellar: :any,                 x86_64_linux:  "62faf8c86e8cfb7f0cef63d02ea8192f9f1b2147bab6cee16a50fbbb91dbb016"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version}"

    system "go", "build", *std_go_args(ldflags:, output: bin/"sidecar"), "./cmd/sidecar"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sidecar --version")
    assert_match "Sidecar requires an interactive terminal",
                 shell_output("#{bin}/sidecar --project #{testpath} 2>&1", 1)
  end
end
