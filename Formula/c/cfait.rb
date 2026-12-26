class Cfait < Formula
  desc "Offline-first terminal task manager with CalDAV sync"
  homepage "https://codeberg.org/trougnouf/cfait"
  url "https://codeberg.org/trougnouf/cfait/archive/v1.2.3.tar.gz"
  sha256 "8f0ef640013661f2e9bce8e209f4945d6b69cd0a51d955774aed13450ee68243"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/trougnouf/cfait.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0f94df21839a93e9c9a1f0db4fa93d307d0630093cbc0a74e12f500c6e4a0117"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "591d1cb4dfd07f0df760630c416112497d3deef1bf7938e543e5161fc2a5044d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1d33b91fdddcf67fd1dc8ec0a2f1eacfe2f6833512f5679737b5a20bf293d7da"
    sha256 cellar: :any,                 arm64_linux:   "cd6c7db274f720eea19b0c7e1bc25953095d06a64ac57399ff8de5f157779e88"
    sha256 cellar: :any,                 x86_64_linux:  "ee018eadf687a725730391c4de66e0e1866e8780b3c242980e4ee3595b53bb1f"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cfait --version")

    cfait = "#{bin}/cfait --root #{testpath}/cfait"
    system "#{cfait} add --no-wait 'Taste the stout' '#homebrew'"
    output = shell_output("#{cfait} list")
    assert_match "Taste the stout", output
    assert_match "#homebrew", output
  end
end
