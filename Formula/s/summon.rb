class Summon < Formula
  desc "Provides on-demand secrets access for common DevOps tools"
  homepage "https://cyberark.github.io/summon/"
  url "https://github.com/cyberark/summon/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "23d97b5a02fbf7d50cbb11af457589d251cddea78303fb2c253e7ac36fd369c1"
  license "MIT"
  head "https://github.com/cyberark/summon.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e031a620b2197aeb477fe825c13d8a323ed21553c935dcbe21984e757533882d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "14ac5a0caeddcd10af2924ea544325cce03f1e6a204a9cf9ac40515830822f04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "14ac5a0caeddcd10af2924ea544325cce03f1e6a204a9cf9ac40515830822f04"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "411161be7d046e53ce06191cc4c23fb943982a82c8c95eb1eaf9019a5716ab7c"
    sha256 cellar: :any,                 x86_64_linux:  "8526bacfcf1b47465d068dbff5e78332f188de5691c307c4b58ff3dbdec3a188"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "tidy"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/cyberark/summon/pkg/version.Tag=#{tap.user}
      -X github.com/cyberark/summon/pkg/version.Version=#{version}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/summon --version")

    # Create dedicated provider directory
    provider_dir = testpath/"providers"
    provider_dir.mkpath

    # Mock summon-env provider, returns fixed secret
    (provider_dir/"summon-env").write <<~SHELL
      #!/bin/bash
      echo -n "my_secret_value"
    SHELL
    chmod 0755, provider_dir/"summon-env"

    ENV["SUMMON_PROVIDER_PATH"] = provider_dir

    # Create secrets.yaml referencing mock provider
    (testpath/"secrets.yml").write <<~EOS
      MY_SECRET: !var secret/path
    EOS

    # Run summon to check secret injection into environment
    output = shell_output("#{bin}/summon -f secrets.yml -- /bin/sh -c 'echo \"$MY_SECRET\"'")
    assert_equal "my_secret_value", output.chomp
  end
end
