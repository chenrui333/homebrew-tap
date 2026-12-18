class Kumo < Formula
  desc "Lightweight AWS service emulator written in Go"
  homepage "https://github.com/sivchari/kumo"
  url "https://github.com/sivchari/kumo/archive/refs/tags/v0.35.0.tar.gz"
  sha256 "331108aa17458c76b35b21231cd8dd73a2ba6e1753f7b1e9843f010d2fa72bd4"
  license "MIT"
  head "https://github.com/sivchari/kumo.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "2716d344306a81f7b1b024a2cfd35874dd7aad3914da470270b88856ec1483fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c66820c2e06282a5d5344c7cf97abb3a6e0b05845a02419d240796b032c060fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c66820c2e06282a5d5344c7cf97abb3a6e0b05845a02419d240796b032c060fa"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0644d5d2855220b30fc821bd445023dacdc6bb343f1e5ad2ac8255307d6f0d0d"
    sha256 cellar: :any,                 x86_64_linux:  "468a5a66baba314dcedeac6af090badca555a36895d12968e21fd4a4a2a1e14b"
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
