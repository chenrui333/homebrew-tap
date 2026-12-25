class Kplay < Formula
  desc "Inspect, scan and forward messages in Kafka topics"
  homepage "https://github.com/dhth/kplay"
  url "https://github.com/dhth/kplay/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "acd4d97b35d9144618dff5ee162503759065c9a8d52a2d56e96d830f7c3bb79d"
  license "MIT"
  head "https://github.com/dhth/kplay.git", branch: "main"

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
