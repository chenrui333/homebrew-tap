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
    manifest_sha256 "056e57ee68eadca5e8d3e7f8e13c1ea989ac65ffa68975b80e7f52794c84df3f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b66306cd0cd076936ac7f3a6ebbff90775671e3df03e96df739add8667fdc303"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b66306cd0cd076936ac7f3a6ebbff90775671e3df03e96df739add8667fdc303"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "43df345e49d42fc530e3bec4321a9b60d50dbd857d63256de02996de9d316db2"
    sha256 cellar: :any,                 x86_64_linux:  "660851ebef29d28ef4ccec1174b96a5891f752e7bc1a07c5338109105d2ae7b1"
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
