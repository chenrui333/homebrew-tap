class Dgop < Formula
  desc "API & CLI for System & Process Monitoring"
  homepage "https://danklinux.com/"
  url "https://github.com/duxlabs-dev/dux-gop/archive/refs/tags/v2.2.2.tar.gz"
  sha256 "57f44e929468b1509fdf2bf4a98b5864136397ddf067fae68c1214db975dea5a"
  license "MIT"
  head "https://github.com/duxlabs-dev/dux-gop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "71a75df910051b18ba31e6ff3e1878d84c84620fc61c062030a4aed7125b0263"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "673585b4fde63153c3134a23eb4210e18b749be7627ad6214e57b33e6be2f340"
    sha256 cellar: :any,                 x86_64_linux: "8849087a63ed2efbc0d7ea81a7d97289f10f3aa77df76466f82eaaca2a8757f3"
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
