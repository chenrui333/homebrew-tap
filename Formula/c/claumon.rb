class Claumon < Formula
  desc "Claude Code dashboard with live rate-limit gauges and usage forecasts"
  homepage "https://github.com/fabioconcina/claumon"
  url "https://github.com/fabioconcina/claumon/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "6bbc15cc769bd2a5b3a6ed9601df8d81d0cd44ac4f3f01c362a0d02c912b9db3"
  license "MIT"
  head "https://github.com/fabioconcina/claumon.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "7514c83dd9214829a33004dcf7191cebb58ca87a34706604f3cbb2bc36bef2b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f6b16c84c3a930e66ea88201b175d725fba27eb6bbd17204d471ec74d0768326"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f6b16c84c3a930e66ea88201b175d725fba27eb6bbd17204d471ec74d0768326"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a8456345e6404fc3d01b8ce1692732746f550f5d9336179f91f164d754147d57"
    sha256 cellar: :any,                 x86_64_linux:  "0d08bf8a4b2423543a1a79dd14e1e3fc756a8d49b000a6e42f54b69fe0f1e720"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X main.version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  service do
    run [opt_bin/"claumon"]
    keep_alive true
    working_dir var
    log_path var/"log/claumon.log"
    error_log_path var/"log/claumon.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/claumon version")

    output = shell_output("#{bin}/claumon diagnostics 2>&1", 2)
    assert_match '"diagnostics" is unavailable in this build', output
  end
end
