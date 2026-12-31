class Dumper < Formula
  desc "CLI utility for creating database backups"
  homepage "https://elkirrs.github.io/dumper/"
  url "https://github.com/elkirrs/dumper/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "2dbdb9c86075ba4afbbcc7b84a4d0a8e4ae1cd66678e8675ef6b1c84118f7360"
  license "MIT"
  head "https://github.com/elkirrs/dumper.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "487037972cf697f44f289f8879f27ddd9e25cd52111376478e87cce46e2b3037"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "010196a2b6a28c14a57224e40a63ea38ee34e99a7f9a49dd33a57c06e7906fe3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "010196a2b6a28c14a57224e40a63ea38ee34e99a7f9a49dd33a57c06e7906fe3"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "280d910470ed08632b95fab5a163eb79b23ef2f8426a6968d622769f9b8ec5bc"
    sha256 cellar: :any,                 x86_64_linux:  "707af4fece869785b778208ed6ec4c41253612e83a71db6260b1479173e180cc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dumper --version")
    cmd = "#{bin}/dumper -config ./notfound.yaml -all=true 2>&1"
    assert_match "configuration loading error", shell_output(cmd, 1)
  end
end
