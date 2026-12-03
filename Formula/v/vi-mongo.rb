class ViMongo < Formula
  desc "MongoDB TUI designed to simplify data visualization and quick manipulation"
  homepage "https://github.com/kopecmaciej/vi-mongo"
  url "https://github.com/kopecmaciej/vi-mongo/archive/refs/tags/v0.3.3.tar.gz"
  sha256 "8b62acb53a052cf341b034917c2bb98a1f14a2049fa909fa4ad9bdf929f65ce7"
  license "Apache-2.0"
  head "https://github.com/kopecmaciej/vi-mongo.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9f015c382ae9d32d9b8d69bad90831573a25eba2200d3b5a05ff11fe2660deef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "68130f38262a0de9ba5420cc6c858d534e6381d915452613e64460ef2d16de00"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "68130f38262a0de9ba5420cc6c858d534e6381d915452613e64460ef2d16de00"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "430952e3f78f7eac55a0d1296bdc93ce4c7f4bc1d02afe20aede02a9faa651ca"
    sha256 cellar: :any,                 x86_64_linux:  "8ee79561b0978f38301cd7da3a3c93c5374897b97fa0dd7ee34b222596ff95de"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/kopecmaciej/vi-mongo/internal/build.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vi-mongo --version")

    output = shell_output("#{bin}/vi-mongo --connection-list")
    assert_match "connection", output.downcase
  end
end
