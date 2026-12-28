class Kaniko < Formula
  desc "Build Container Images In Kubernetes"
  homepage "https://github.com/chainguard-forks/kaniko"
  url "https://github.com/chainguard-forks/kaniko/archive/refs/tags/v1.25.25.tar.gz"
  sha256 "2ec0523e5940210c109752217e3267177eddf8f782484be1e00d9f45819d6e2b"
  license "Apache-2.0"
  head "https://github.com/chainguard-forks/kaniko.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ef87ebe9dc0841ad06228372e3d97c3d557c499d8eb7f4fdbe2a48818b7c491e"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "77c180743c410f5220cd0df3e8d60a24502cae20feffdc15294b9329c758508b"
    sha256 cellar: :any,                 x86_64_linux: "335e2b358103465c7fcd2bbc847264e3ab0adc1398afd4576dee37a5f0dff83d"
  end

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def install
    ldflags = "-X github.com/chainguard-dev/kaniko/pkg/version.version=#{version}"

    %w[executor warmer].each do |cmd|
      system "go", "build", *std_go_args(ldflags:, output: bin/"kaniko-#{cmd}"), "./cmd/#{cmd}"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kaniko-executor version")
  end
end
