class Justray < Formula
  desc "Terminal VPN client"
  homepage "https://github.com/luynrs/justray"
  url "https://github.com/luynrs/justray/archive/refs/tags/v1.9.4.tar.gz"
  sha256 "c8e69bbe9abe7241f1fa40b653512494a0dd0d118c23a021751f7dba496e2135"
  license "GPL-3.0-only"
  head "https://github.com/luynrs/justray.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f0089ce42989886366a63920c7929c42a98f6bc730a9350c575616c5f7259247"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d4323fb3cab2e6612a527d72a2bfa3f256cf59a00cd7192fddbe80d21a9d238e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2b5fe5ec4a779ab72a323eb2702c9a54cf43fb66af63dc9889514b7c0ed0df8c"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1cf42b0073be2c240939e8c4966b0d91daa524c15a8f7ed5776739c727b59be2"
    sha256 cellar: :any,                 x86_64_linux:  "8130bffa8528f5cb6a6fb51b351c36a25fa76d07fcd52a672b932cdbaeb22a26"
  end

  # Match upstream release CI; sing-box relies on private HTTP/2 symbols.
  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/luynrs/justray/internal/version.Version=#{version}"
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
