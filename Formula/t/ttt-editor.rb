class TttEditor < Formula
  desc "Terminal editor with LSP and Git integration"
  homepage "https://github.com/eugenioenko/ttt"
  url "https://github.com/eugenioenko/ttt/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "7e26497e95be03a8753edf9dfb49a3c93fbe3a910d3d6ac3c8220a2a3eb1bd13"
  license "MIT"
  head "https://github.com/eugenioenko/ttt.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6f67d05f3fe35444ee23ec63478a9263780c6c0df7814d44cd771fbf1a6cc732"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0f366cdbab2b56738fd48cb078beaa68131e47892cefe7cca5da0b61915cd3da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0f366cdbab2b56738fd48cb078beaa68131e47892cefe7cca5da0b61915cd3da"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "30b9c5cce7117a81ff256b01f063ebbecb0d4a1fcbf406b5db02455f927f14cb"
    sha256 cellar: :any,                 x86_64_linux:  "74365a98da9fa53e715f26214dcd3d5cf65ec59eacd6f7c8794c673da1b2fe5e"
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
