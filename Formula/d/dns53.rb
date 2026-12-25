class Dns53 < Formula
  desc "Dynamic DNS within Amazon Route 53 for EC2 instances"
  homepage "https://github.com/purpleclay/dns53"
  url "https://github.com/purpleclay/dns53/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "1a8b928b4ad87dc659f0746040cfd2c53e5c9361b591872d873a536e94d9b52a"
  license "MIT"
  head "https://github.com/purpleclay/dns53.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "df29c2de2fe48af5902cf550282585c828fec5b563c841db745185583be3b258"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f51f0595921d9be229452c695250680aa01d8c9aab45cc626e620192573bd8de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f51f0595921d9be229452c695250680aa01d8c9aab45cc626e620192573bd8de"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "dbd4141217e6d277928ef6d24ac97e4fe0bb764df16f657f42ddc246aa8830e3"
    sha256 cellar: :any,                 x86_64_linux:  "919362913697050c94852dca2e1dcc42113ef08ffafcf0737edf52c186cdb5de"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=v#{version} -X main.gitBranch=main -X main.buildDate=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"dns53", shell_parameter_format: :cobra)
    (man1/"dns53.1").write Utils.safe_popen_read(bin/"dns53", "man")
  end

  test do
    assert_equal "v#{version}", shell_output("#{bin}/dns53 version --short")

    # dns53 reads instance tags from the EC2 metadata service, which only exists on EC2.
    ENV["AWS_EC2_METADATA_DISABLED"] = "true"
    output = shell_output("#{bin}/dns53 tags --region us-east-1 2>&1", 1)
    assert_match "access disabled to EC2 IMDS", output
    refute_match "panic", output
  end
end
