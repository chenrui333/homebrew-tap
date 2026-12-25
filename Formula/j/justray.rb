class Justray < Formula
  desc "Terminal VPN client"
  homepage "https://github.com/luynrs/justray"
  url "https://github.com/luynrs/justray/archive/refs/tags/v1.9.8.tar.gz"
  sha256 "ad0107d18db4cc17c5e1baf35b0b6d2f53b3373079c022b52a334e84ff763600"
  license "GPL-3.0-only"
  head "https://github.com/luynrs/justray.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "bbb79d56eabd4c393d198885b29c0568aaacca31143621c53fd9b10ae1ab0efa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5f1b83a537208160ee9f44e07e8f3a2103db193c64f8b92b617f210edf3fbdf1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9a799f62c689fd3fa302dc5f5f38609330803ca9f7b138f96ff8d208a27d4e2c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f597f1afd5493700121e3e058bacae1c3d5ca495250805389f18042b5ddb5004"
    sha256 cellar: :any,                 x86_64_linux:  "9c17aa5adefc979b5d9317093fe75da3fe9628e0bf2c209d230b52cf753911a8"
  end

  # Match upstream release CI; sing-box relies on private HTTP/2 symbols.
  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/luynrs/justray/internal/version.Current=#{version}"
    tags = "with_quic,with_utls,with_gvisor,with_grpc,with_xhttp"
    %w[justray justrayd].each do |name|
      system "go", "build", *std_go_args(output: bin/name, ldflags:), "-tags=#{tags}", "./cmd/#{name}"
    end
    bin.install_symlink "justray" => "jray"
    generate_completions_from_executable(bin/"justray", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"justrayd"]
    keep_alive true
    log_path var/"log/justrayd.log"
    error_log_path var/"log/justrayd.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/justray --version")
    assert_path_exists bin/"justrayd"
    output = shell_output("#{bin}/justray invalid-command 2>&1", 1)
    assert_match 'unknown command "invalid-command"', output
  end
end
