class Kumo < Formula
  desc "Lightweight AWS service emulator written in Go"
  homepage "https://github.com/sivchari/kumo"
  url "https://github.com/sivchari/kumo/archive/refs/tags/v0.35.0.tar.gz"
  sha256 "331108aa17458c76b35b21231cd8dd73a2ba6e1753f7b1e9843f010d2fa72bd4"
  license "MIT"
  head "https://github.com/sivchari/kumo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "516bdc584c5851542940c4db0e5f18daad358d3b1321930741473b3baef13eec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c0ad9815236873ef242b5cdcbe052e5b91d9a5937e40198f17439c5e3c554d9f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c0ad9815236873ef242b5cdcbe052e5b91d9a5937e40198f17439c5e3c554d9f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b344d814cdbdff2b5811d828a1f139aa6eca713be7d44c3a06a3351f10d4c737"
    sha256 cellar: :any,                 x86_64_linux:  "f0c7d2a6997e704a4721ec0338dbe99b6fbe30d643967deb7311cdb3cd952687"
  end

  depends_on "go" => :build

  # kumo is a local AWS emulator server; the test checks its loopback health endpoint.
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    (var/"kumo").mkpath

    system "go", "build", *std_go_args, "./cmd/kumo"
  end

  service do
    run [opt_bin/"kumo"]
    keep_alive true
    working_dir var/"kumo"
    environment_variables KUMO_DATA_DIR: var/"kumo"
  end

  test do
    log_file = testpath/"kumo.log"
    data_dir = testpath/"data"

    with_test_process "env", "KUMO_DATA_DIR=#{data_dir}", bin/"kumo", [:out, :err] => log_file.to_s do
      15.times do
        break if quiet_system "curl", "-fsS", "http://127.0.0.1:4566/health"

        sleep 1
      end

      assert_match '{"status":"healthy"}', shell_output("curl -fsS http://127.0.0.1:4566/health")
    end
  end
end
