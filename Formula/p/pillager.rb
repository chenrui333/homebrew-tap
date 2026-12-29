class Pillager < Formula
  desc "Search file systems for secrets and other sensitive information"
  homepage "https://github.com/brittonhayes/pillager"
  url "https://github.com/brittonhayes/pillager/archive/refs/tags/v0.12.4.tar.gz"
  sha256 "404368fe6062eb96a251254d83e2cdd2ce4c9249c3ccc9aa15cb0a89f606866a"
  # The binary links the Sliver client, which is GPL-3.0.
  license all_of: ["MIT", "GPL-3.0-or-later"]
  revision 1
  head "https://github.com/brittonhayes/pillager.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f91d7e2a7e990af30ea34f592f8304ca7185ce9484bc68b5a208ade61b3007c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bbd17c8cb6757291ccdbd7ef475e672b647684bccb3423c0d33dccc156a37231"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "bbd17c8cb6757291ccdbd7ef475e672b647684bccb3423c0d33dccc156a37231"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "03070c9b92a2b9db2b3b7d777fdd364c40e75d4dfd78b6f5e8a195f3a302ceb0"
    sha256 cellar: :any,                 x86_64_linux:  "776a812182660ca99046e554bb03287904a2152763069a8117ac072ea0e231b1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X github.com/brittonhayes/pillager/internal/commands.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/pillager"

    generate_completions_from_executable(bin/"pillager", shell_parameter_format: :cobra)

    # The licenses of these linked modules require shipping their terms or notices.
    {
      "github.com/aws/aws-sdk-go-v2" => %w[LICENSE.txt NOTICE.txt],
      "github.com/aws/smithy-go"     => %w[LICENSE NOTICE],
      "github.com/bishopfox/sliver"  => %w[LICENSE],
      "google.golang.org/grpc"       => %w[LICENSE NOTICE.txt],
      "gopkg.in/yaml.v2"             => %w[LICENSE LICENSE.libyaml NOTICE],
    }.each do |mod, files|
      source = Utils.safe_popen_read("go", "list", "-m", "-f", "{{.Dir}}", mod).chomp
      (doc/"licenses"/mod).mkpath
      files.each { |file| cp "#{source}/#{file}", doc/"licenses"/mod }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pillager version")

    (testpath/"pillager.toml").write <<~TOML
      [[rules]]
      id = "brew-token"
      description = "Brew token"
      regex = '''brew_[0-9a-f]{16}'''
    TOML
    sample = "brew_#{"0a1b2c3d" * 2}"
    (testpath/"src/app.env").write "SAMPLE=#{sample}\n"
    (testpath/"clean/app.env").write "SAMPLE=\n"

    findings = JSON.parse(shell_output("#{bin}/pillager hunt --config pillager.toml src"))
    assert_equal [sample], findings.map { |finding| finding["Secret"] }
    assert_equal "src/app.env", findings.first["File"]
    assert_equal "[]\n", shell_output("#{bin}/pillager hunt --config pillager.toml clean")
  end
end
