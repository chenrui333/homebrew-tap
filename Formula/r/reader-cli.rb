class ReaderCli < Formula
  desc "Readable view of web pages and emails for the command-line"
  homepage "https://github.com/mrusme/reader"
  url "https://github.com/mrusme/reader/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "d71448bbeae5054cf8ec31856a29782ecc37be50a7722d99b747e3952186ac45"
  license "GPL-3.0-only"

  # Upstream moved to the SEGV License, which is not an open-source license, after this release.
  livecheck do
    skip "0.6.0 is the last GPL-licensed release"
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "82788c7a56f97283ba53f759407fcd9cb3ce2bf5db7c73635bd88795997e8978"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3c6bd577a3632cdc02fc63e9ad35f63c7835d5a8e996175df5fb9be46b64d955"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "3c6bd577a3632cdc02fc63e9ad35f63c7835d5a8e996175df5fb9be46b64d955"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d2f077223f07cb1edb48282f5acb908fefb34af849ed47678ce2ecb8bd6dfba0"
    sha256 cellar: :any,                 x86_64_linux:  "2f7f6bd6c2d311c4e238131c53c5ab1d99407eced38901ecd1cfac614bdbf32d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w", output: bin/"reader")
  end

  def caveats
    <<~EOS
      This is reader 0.6.0, the last release under the GPL. Newer releases use
      the SEGV License and are not packaged here.
    EOS
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    text = "<p>Homebrew installs packages from formulae, which describe how to build them.</p>" * 10
    (testpath/"page.html").write <<~HTML
      <html><head><title>Brewing notes</title></head>
      <body><nav>Menu</nav><article>#{text}<p>See <a href="https://brew.sh/">the website</a>.</p></article></body></html>
    HTML
    output = shell_output("#{bin}/reader --image-mode none --markdown-output page.html")
    assert_match "# Brewing notes", output
    assert_match "[the website](https://brew.sh/)", output

    (testpath/"mail.eml").write <<~EOS
      Subject: Receipt
      Content-Type: text/html; charset=utf-8

      <b>Total: 5 EUR</b>
    EOS
    assert_match "**Total: 5 EUR**", shell_output("#{bin}/reader --eml -i none -o mail.eml")
  end
end
