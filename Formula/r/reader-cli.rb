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
