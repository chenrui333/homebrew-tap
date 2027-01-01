class Webhix < Formula
  desc "Self-hosted webhook inspector with single binary and SQLite"
  homepage "https://github.com/GaIsBax/Webhix"
  url "https://github.com/GaIsBax/Webhix/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "f54e48d03b2ee783b5659766f3b069aad432afa1faa6370a62b13d0ae3299bcc"
  license "AGPL-3.0-only"
  revision 1
  head "https://github.com/GaIsBax/Webhix.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "30c96cd4052b94c6cb12550a21793739f779b1739193f92adc46812855437e71"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b2daac7dd621a6c51501bf2796922ef875d34aaa103dc44ec247f9aeb38cf6f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "01ee43c7201c8afbca0c77f070a5703cfcf2010f16b5133916937eae35b62519"
    sha256 cellar: :any,                 arm64_linux:   "12f95516fca957c35675eda8560c1300b460528ea80cfee32602c4c2ba32bbbb"
    sha256 cellar: :any,                 x86_64_linux:  "a60c8622c136a3a7316ceadd9e217c59173fc33d5de9a092ebb191bc7c1f7ff2"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "go", "build", *std_go_args, "./cmd/webhix"
  end

  test do
    assert_match "webhix", shell_output("#{bin}/webhix --help 2>&1")

    # The server creates its database before it rejects the invalid address.
    ENV["WEBHIX_ADDR"] = "invalid"
    ENV["WEBHIX_DB_PATH"] = testpath/"data"
    output = shell_output("#{bin}/webhix serve 2>&1", 1)
    assert_match "successfully migrated database", output
    assert_path_exists testpath/"data/webhix.db"
  end
end
