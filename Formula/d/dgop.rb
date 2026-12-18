class Dgop < Formula
  desc "API & CLI for System & Process Monitoring"
  homepage "https://danklinux.com/"
  url "https://github.com/AvengeMedia/dgop/archive/refs/tags/v2.2.1.tar.gz"
  sha256 "d21cf48a3e62925347d8d98932f9570f29622bd30703d7baedeb85a5a03bb695"
  license "MIT"
  head "https://github.com/AvengeMedia/dgop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a848ebaab8a7dfcd2f12235431c91dfb6997e3a822b47bebb188c4792b18dc8b"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "dbe7f9607584cf9f9bbe3f62e01aaa553c91e4854d3f2e12e9496e7b671cbbe0"
    sha256 cellar: :any,                 x86_64_linux: "7a1da666021334e38ea1335728e5e70e15bc1c88729b921d91b3d456e55de138"
  end

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.buildTime=#{time.iso8601} -X main.commit=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/dgop"

    generate_completions_from_executable bin/"dgop", shell_parameter_format: :cobra
  end

  test do
    require "json"

    assert_match version.to_s, shell_output("#{bin}/dgop version")

    cpu = JSON.parse(shell_output("#{bin}/dgop cpu --json"))
    memory = JSON.parse(shell_output("#{bin}/dgop memory --json"))

    assert_predicate cpu["count"], :positive?
    assert_predicate memory["total"], :positive?
  end
end
