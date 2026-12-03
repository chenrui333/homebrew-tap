class Gommit < Formula
  desc "Enforce git message commit consistency"
  homepage "https://github.com/antham/gommit"
  url "https://github.com/antham/gommit/archive/refs/tags/v2.13.0.tar.gz"
  sha256 "8050eaef69f5729bd9000855859a60b7d6403db30d1e9ca7776034428ab1e873"
  license "Apache-2.0"
  revision 1
  head "https://github.com/antham/gommit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0480d578d3f4a467a5d25238d625c9985b4f5fc5322432df4f768bef895aa067"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9f43bec16c4798341e62c7ce1aa743c38d554b7a2e4f3e26ffe240e10e17bd14"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9f43bec16c4798341e62c7ce1aa743c38d554b7a2e4f3e26ffe240e10e17bd14"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "45a019258cc6f960173895a11bac6b360578499b8b13f3cee7f6035c96fe74a6"
    sha256 cellar: :any,                 x86_64_linux:  "2351196c518275f1893e37ed4ee90fd6d8edf4406df4e2cbabd5e2354656045f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -X github.com/antham/gommit/gommit.appVersion=#{version}")

    generate_completions_from_executable(bin/"gommit", shell_parameter_format: :cobra)
  end

  test do
    (testpath/".gommit.toml").write <<~TOML
      [config]
      exclude-merge-commits=true
      check-summary-length=true
      summary-length=72

      [matchers]
      simple=".+? : [a-z0-9].+"

      [examples]
      a_simple_commit="module : a commit message"
    TOML

    assert_match version.to_s, shell_output("#{bin}/gommit version")
    assert_match "Everything is ok", shell_output("#{bin}/gommit check message 'brew : test commit'")

    output = shell_output("#{bin}/gommit check message invalid", 1)
    assert_match "no template match commit message", output
  end
end
