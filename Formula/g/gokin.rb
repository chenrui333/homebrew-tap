class Gokin < Formula
  desc "AI-powered CLI assistant for code"
  homepage "https://gokin.ginkida.dev"
  url "https://github.com/ginkida/gokin/archive/refs/tags/v0.105.2.tar.gz"
  sha256 "5cdc493a7c306940b87d3c71e6e8c51c6d924315eed24db66d4f917d26af846a"
  license "MIT"
  head "https://github.com/ginkida/gokin.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "320b38e7225a9c184da2af771367f1ccabc7b5f575ed41e1e9c3a6a932af6513"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "f64455898e644938bcceec7df6e1b2a4433aa5342172086b3db773d6ab6731cd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c0d033aea4bdccec0358eb74b72b20a915e3bf157a3a0d96399fe8e270fd5e4e"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5e794ea1c3468b9b33603261c5db15c85f81867b3d9c6b72150d1d356a13fd63"
    sha256 cellar: :any,                 x86_64_linux:  "fdb8fe3f1c431748dcd484d151cb73001012dff03fb9f14ede3cd3f6ceb2678e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/gokin"

    generate_completions_from_executable(bin/"gokin", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gokin version")
    assert_match "API key not configured", shell_output("#{bin}/gokin doctor")
  end
end
