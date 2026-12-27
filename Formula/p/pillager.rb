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
    manifest_sha256 "a4357ba824ca80c229cf3e4eb7d14de87bfbc7c0cc59c020457e078aad1562e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "6d6d58557e7b3a7f1d2fbae20bdaf00df717f2710e597dfbcb4db4c4b92cd17c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6d6d58557e7b3a7f1d2fbae20bdaf00df717f2710e597dfbcb4db4c4b92cd17c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5e8e7f40d0a010aca208a6981396c4f024d394245d7c17fd32b2d02bb552085f"
    sha256 cellar: :any,                 x86_64_linux:  "4465d7b6fa2099e2e9c9b29e6626e99d8288a55557693810adf304ca4a45f47f"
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
