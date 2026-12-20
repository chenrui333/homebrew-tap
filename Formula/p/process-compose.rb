class ProcessCompose < Formula
  desc "Flexible scheduler for non-containerized applications"
  homepage "https://f1bonacc1.github.io/process-compose/"
  url "https://github.com/F1bonacc1/process-compose/archive/refs/tags/v1.130.0.tar.gz"
  sha256 "1a0c1ff538d198a8432c2125d0213e352e816dbd2588d913e19952af4b7aebde"
  license "Apache-2.0"
  head "https://github.com/F1bonacc1/process-compose.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "08a1bb84dc19ec2ec7c8d07e5bd9f7ca73596f9f8f118ada26dd604ceb2be29a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "28a4ca0d6596ec2ec1d9768bb285b85bf12616e9cf1818e84464672d3f3e9464"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "97d4bb43759c0bc068d2c04d2d82f579b3d5bdfa5c1d1b5301331876a7f7d827"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "02057991f56dd44b04417bbab3e39f8dd148c1d403d6398d9d8ab206d5c12879"
    sha256 cellar: :any,                 x86_64_linux:  "c20d6a18a2e8c26b9bd572b643cc8afd7b899c02348e7357a2d703797bacdf38"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/f1bonacc1/process-compose/src/config.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./"

    generate_completions_from_executable(bin/"process-compose", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"process-compose.yaml").write <<~YAML
      version: "0.5"
      processes:
        hello:
          command: /usr/bin/printf 'hello'
    YAML

    assert_match version.to_s, shell_output("#{bin}/process-compose version --short")

    output = shell_output("#{bin}/process-compose -f #{testpath}/process-compose.yaml --dry-run 2>&1")
    assert_match "Validated 1 configured processes", output
  end
end
