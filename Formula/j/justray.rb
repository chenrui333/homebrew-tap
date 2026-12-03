class Justray < Formula
  desc "Terminal VPN client"
  homepage "https://github.com/luynrs/justray"
  url "https://github.com/luynrs/justray/archive/refs/tags/v1.9.5.tar.gz"
  sha256 "b695e4d3f931dc5a0d7a2bb2f67c8a46d71599dd58d5691e9d1819c722df6663"
  license "GPL-3.0-only"
  head "https://github.com/luynrs/justray.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6db0849372e2f8382499688262658885f28bd63fcacf44fbdabbacd4b48440e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d1a28260feae95d1479fb6f04ad91baaf82cb8f9fbc045b9bece0757f0e54dec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "28b00db55d82538b3a07fde1f49fc1bceac836fc98fbb67e851da1084b487340"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "e92e4f1d5dbf63a9c484b2943bc99cb3e5ab84782035ab279c13423fc88d7988"
    sha256 cellar: :any,                 x86_64_linux:  "7175c4db7850dd2fee98195dfbab548e10b4d9e095894f570364b2212d54e306"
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
