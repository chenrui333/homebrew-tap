class Octoscope < Formula
  desc "Terminal dashboard for your GitHub account"
  homepage "https://github.com/gfazioli/octoscope"
  url "https://github.com/gfazioli/octoscope/archive/refs/tags/v0.42.1.tar.gz"
  sha256 "cd5b644ef5b852fe2aebff1171f9f13369d8038694f275018b053d28a7210bd4"
  license "MIT"
  head "https://github.com/gfazioli/octoscope.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5607e59b2d6a7dd971df578af43a01215e8929eb1420ce708b4bdd78e06dc2ba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "0673b596bd917732d40d5943021e42b24b4d97bd272ffa72f141efc79b3d929b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0673b596bd917732d40d5943021e42b24b4d97bd272ffa72f141efc79b3d929b"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "93c04712b2517ab4a3116d02a6953d86407fcd6d01d1409b0719fca2f5f013e2"
    sha256 cellar: :any,                 x86_64_linux:  "fe64dcd3866a5a25a0f4e092a84c6924d2a860870668569f5c4a3c633405832d"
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
