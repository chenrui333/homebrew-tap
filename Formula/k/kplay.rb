class Kplay < Formula
  desc "Inspect, scan and forward messages in Kafka topics"
  homepage "https://github.com/dhth/kplay"
  url "https://github.com/dhth/kplay/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "acd4d97b35d9144618dff5ee162503759065c9a8d52a2d56e96d830f7c3bb79d"
  license "MIT"
  head "https://github.com/dhth/kplay.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6552209a820368c1a104f4c95f3290283ef342b2cfff38fbdee1d4ab10100fc6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "488b53f618fee17570f03c43ad2cd80b7aad1bf7fa87604f11fb715292f7c703"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "488b53f618fee17570f03c43ad2cd80b7aad1bf7fa87604f11fb715292f7c703"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3fb91a4de863a4143745a4ec75c0fc9b517b27643610fea8c94e8ad6cab009b9"
    sha256 cellar: :any,                 x86_64_linux:  "4ff295f6edd3cee74b17e60c84d551b79d5964ad96780354f27b867dc2f66480"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    (testpath/"kplay.yml").write <<~YAML
      profiles:
        - name: local
          authentication: none
          encodingFormat: json
          brokers:
            - 127.0.0.1:9092
          topic: brew-test
    YAML
    ENV["KPLAY_CONFIG_PATH"] = testpath/"kplay.yml"

    output = shell_output("#{bin}/kplay scan local --from-offset 0:1000 --debug")
    assert_match(/topic\s+brew-test/, output)
    assert_match(/brokers\s+127\.0\.0\.1:9092/, output)
    assert_match(/partition offsets\s+map\[0:1000\]/, output)

    output = shell_output("#{bin}/kplay tui missing --debug 2>&1", 1)
    assert_match "profile not found; available profiles: [local]", output
  end
end
