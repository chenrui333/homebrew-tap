# framework: urfave/cli
class Cmdx < Formula
  desc "Task runner"
  homepage "https://github.com/suzuki-shunsuke/cmdx"
  url "https://github.com/suzuki-shunsuke/cmdx/archive/refs/tags/v2.0.4.tar.gz"
  sha256 "864dda04fb596e26b92dac9ffd394143365fa0ee8a8590e6151da26985c788a5"
  license "MIT"
  head "https://github.com/suzuki-shunsuke/cmdx.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "efab39d5c9bb1606581ca6feb1c1f5adfd53e6372c5e1cf716f2811a5bb5ea26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a541e0e29819aa98116212b37f48706d3ec8ad180d4541664508569c32923cd0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a541e0e29819aa98116212b37f48706d3ec8ad180d4541664508569c32923cd0"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0b9022910880bbab2547ec98b7996ba3714a8c3f36c71916f6aea74168073e53"
    sha256 cellar: :any,                 x86_64_linux:  "14252c29cc68e38bd99b05a35996c1723cecfe8cba6a66e876d45d3879bf21cb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/cmdx"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cmdx version")

    (testpath/"cmdx.yml").write <<~YAML
      version: 1
      tasks:
        - name: hello
          script: echo "Hello, World!"
    YAML

    output = shell_output("#{bin}/cmdx hello")
    assert_match "Hello, World!", output
  end
end
