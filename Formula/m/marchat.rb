class Marchat < Formula
  desc "Terminal chat with WebSockets, E2E encryption, plugins, and file sharing"
  homepage "https://github.com/Cod-e-Codes/marchat"
  url "https://github.com/Cod-e-Codes/marchat/archive/refs/tags/v1.3.11.tar.gz"
  sha256 "1c674f1feb8a203d0d8c9b3ff83f4c469175d3b8b4b60b703b629202004b2eda"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1e847fab42a39e10a210bc590020f4fcd9e0b8773fa58f7f40b1848520d845d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "940dbd55bc2d6e1c64469e27673ab33ea46a3ec21ef04d1f4d9c7b3553b10953"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "940dbd55bc2d6e1c64469e27673ab33ea46a3ec21ef04d1f4d9c7b3553b10953"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8df50e46de90335842d665927f64f541ed5be7e8f301d9966858c3a48f860dc4"
    sha256 cellar: :any,                 x86_64_linux:  "f139d01aff3653e293e6166be42f24740fc004d8c5a34d82d1f434aaa5d83f93"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/Cod-e-Codes/marchat/shared.ClientVersion=#{version}
      -X github.com/Cod-e-Codes/marchat/shared.ServerVersion=#{version}
      -X github.com/Cod-e-Codes/marchat/shared.BuildTime=#{time.iso8601}
      -X github.com/Cod-e-Codes/marchat/shared.GitCommit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/server"
  end

  test do
    ENV["MARCHAT_ADMIN_KEY"] = "your-generated-key"
    ENV["MARCHAT_USERS"] = "admin1,admin2"
    ENV["MARCHAT_DOCTOR_NO_NETWORK"] = "1"

    report = JSON.parse(shell_output("#{bin}/marchat -doctor-json"))
    assert_equal version.to_s, report["version"]
    checks = report["checks"].to_h { |check| [check["id"], check] }
    assert_equal "ok", checks["config_validate"]["status"]
    assert_match "TLS not configured", checks["tls"]["message"]
    assert_equal "ok", checks["db_ping"]["status"]
    assert report["update"]["skipped"]
  end
end
