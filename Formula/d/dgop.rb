class Dgop < Formula
  desc "API & CLI for System & Process Monitoring"
  homepage "https://danklinux.com/"
  url "https://github.com/duxlabs-dev/dux-gop/archive/refs/tags/v2.2.2.tar.gz"
  sha256 "57f44e929468b1509fdf2bf4a98b5864136397ddf067fae68c1214db975dea5a"
  license "MIT"
  head "https://github.com/duxlabs-dev/dux-gop.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0d46204f9baa2e72dffad10145525e039aacab2ac76c5ba27539037e5181774a"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "6f20735fbf66455b720bcde09509fb6bf70500624d6d670d031b5621c8c3a9e9"
    sha256 cellar: :any,                 x86_64_linux: "f20837f4f85e50d2e394131afa35be788038148cbab079cb24a38303ec55e343"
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
