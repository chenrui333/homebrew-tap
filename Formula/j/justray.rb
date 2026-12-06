class Justray < Formula
  desc "Terminal VPN client"
  homepage "https://github.com/luynrs/justray"
  url "https://github.com/luynrs/justray/archive/refs/tags/v1.9.6.tar.gz"
  sha256 "6bf7819fb04ebe2ba50500076d63522c055d9b72fdb77873aeb6445746528626"
  license "GPL-3.0-only"
  head "https://github.com/luynrs/justray.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "e498406f59d027d0600e6f9d25d6c88ad86e689b4574dee13ba6a39cf4a475be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d57557ae542a641108c83fc288079d6459fc6ffe1b7f3942ed76570017dc7240"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "980480305008ab3abf0c1ee44721e2bd66fb5d84abcf5c49c67339b610cdb71a"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "cb29736652bb1a527b7e014c70c14b63837262a37cfd8aa4dc982e0e871564cb"
    sha256 cellar: :any,                 x86_64_linux:  "d7cd9c0f7ace34ddfee30bf2579a27249d2e8d510f2e14bb86d07a6a182c94f0"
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
