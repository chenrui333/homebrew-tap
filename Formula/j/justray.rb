class Justray < Formula
  desc "Terminal VPN client"
  homepage "https://github.com/luynrs/justray"
  url "https://github.com/luynrs/justray/archive/refs/tags/v1.9.8.tar.gz"
  sha256 "ad0107d18db4cc17c5e1baf35b0b6d2f53b3373079c022b52a334e84ff763600"
  license "GPL-3.0-only"
  head "https://github.com/luynrs/justray.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "55425b0f820a26ab4166642b2428f2b038969387465edad8ca62b69791cceeb1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b63389553608289c0375ed14958fadf322f3d2b30ac37dcdc4ddd008d988de59"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3c38e1466150047ffdacf908ae50a9065f3caf4a4bac642de8e6132296f02e23"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d27c9e5a0e90ddfae69850f30e821013f7acf7f019e533729ad604c676d9b857"
    sha256 cellar: :any,                 x86_64_linux:  "9c9808bcfbef9d003e322988e299ba9e78a05e8967e4c50e54604ddee95fc50d"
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
