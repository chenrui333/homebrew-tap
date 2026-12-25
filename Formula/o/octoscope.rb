class Octoscope < Formula
  desc "Terminal dashboard for your GitHub account"
  homepage "https://github.com/gfazioli/octoscope"
  url "https://github.com/gfazioli/octoscope/archive/refs/tags/v0.43.0.tar.gz"
  sha256 "c12d71339792f1fb58d808cfcde79a1d162c0b48bec47b6cd461214879ba762d"
  license "MIT"
  head "https://github.com/gfazioli/octoscope.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6123fc00ae5b444e5b87b40d84da135dc295abde2554399be3b20a6b1d6339ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c727a9ee523f2c28809f156f767553ce379711d8bb511178a833992186b9f424"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c727a9ee523f2c28809f156f767553ce379711d8bb511178a833992186b9f424"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "41ce13fef75030fc4604da612224a35f3ae82fef9c215005055a7bdc488bb750"
    sha256 cellar: :any,                 x86_64_linux:  "e9c98b46dc745a058557f68eded277a03ce24dc71791cda220a1e085b69c1a7e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/octoscope --version 2>&1")

    output = shell_output("#{bin}/octoscope --theme invalid 2>&1", 2)
    assert_match 'unknown theme "invalid"', output

    ENV["NO_COLOR"] = "1"
    assert_match(/Available themes:.*high-contrast.*phosphor/m, shell_output("#{bin}/octoscope --theme list"))
  end
end
