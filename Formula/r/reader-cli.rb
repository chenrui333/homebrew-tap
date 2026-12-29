class ReaderCli < Formula
  desc "Readable view of web pages and emails for the command-line"
  homepage "https://github.com/mrusme/reader"
  url "https://github.com/mrusme/reader/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "d71448bbeae5054cf8ec31856a29782ecc37be50a7722d99b747e3952186ac45"
  license "GPL-3.0-only"
  revision 1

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

  # Remove go-cloudflare-scraper, which has no license. It answers an old kind of Cloudflare challenge.
  patch :DATA

  # The test downloads a page from a local server.
  allow_network_access! :test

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

    # Without CycleTLS, reader downloads with the function that the patch changes.
    page = (testpath/"page.html").read
    server = TCPServer.new("127.0.0.1", 0)
    url = "http://127.0.0.1:#{server.addr[1]}/"
    request = +""
    thread = Thread.new do
      client = server.accept
      while (line = client.gets) && line != "\r\n"
        request << line
      end
      client.write "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nContent-Length: #{page.bytesize}\r\n" \
                   "Connection: close\r\n\r\n#{page}"
      client.close
    end
    output = shell_output("#{bin}/reader --no-cycletls --image-mode none --markdown-output #{url}")
    assert_match "# Brewing notes", output
    assert_match "Googlebot", request
    assert_match "Referer: #{url}", request

    (testpath/"mail.eml").write <<~EOS
      Subject: Receipt
      Content-Type: text/html; charset=utf-8

      <b>Total: 5 EUR</b>
    EOS
    assert_match "**Total: 5 EUR**", shell_output("#{bin}/reader --eml -i none -o mail.eml")
  ensure
    thread&.kill
    server&.close
  end
end

__END__
diff --git a/crawler/crawler.go b/crawler/crawler.go
index efec224..3d33f76 100644
--- a/crawler/crawler.go
+++ b/crawler/crawler.go
@@ -13,7 +13,6 @@ import (
 	"golang.org/x/net/publicsuffix"
 
 	"github.com/Danny-Dasilva/CycleTLS/cycletls"
-	scraper "github.com/memclutter/go-cloudflare-scraper"
 
 	"github.com/go-shiori/go-readability"
 )
@@ -135,14 +134,8 @@ func (c *Crawler) FromHTTP() error {
 		return err
 	}
 
-	transport, err := scraper.NewTransport(http.DefaultTransport)
-	if err != nil {
-		return err
-	}
-
 	client := &http.Client{
-		Jar:       jar,
-		Transport: transport,
+		Jar: jar,
 	}
 
 	req, err := http.NewRequest("GET", c.sourceLocation, nil)
@@ -159,6 +152,8 @@ func (c *Crawler) FromHTTP() error {
 		"en-US,en;q=0.5")
 	req.Header.Set("DNT",
 		"1")
+	req.Header.Set("Referer",
+		c.sourceLocation)
 
 	resp, err := client.Do(req)
 	if err != nil {
diff --git a/go.mod b/go.mod
index 640af55..2bf0736 100644
--- a/go.mod
+++ b/go.mod
@@ -11,7 +11,6 @@ require (
 	github.com/emersion/go-message v0.18.2
 	github.com/go-shiori/go-readability v0.0.0-20251205110129-5db1dc9836f0
 	github.com/mattn/go-sixel v0.0.12
-	github.com/memclutter/go-cloudflare-scraper v0.0.0-20220907170638-a1faa8b189bd
 	github.com/spf13/cobra v1.10.2
 	go.uber.org/zap v1.28.0
 	golang.org/x/crypto v0.54.0
