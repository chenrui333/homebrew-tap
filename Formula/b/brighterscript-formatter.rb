class BrighterscriptFormatter < Formula
  desc "Code formatter for BrighterScript (and BrightScript)"
  homepage "https://github.com/rokucommunity/brighterscript-formatter"
  url "https://registry.npmjs.org/brighterscript-formatter/-/brighterscript-formatter-1.8.6.tgz"
  sha256 "7b402159371f789483307758d3a2b2cb127b4a0d33dbf73ae2c381a3ee991f80"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f1b3898de2f51f1fa53eefd9f0546017782b4d2330837dec1aa0081eccbc0b7f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "668cb9e7cc9503c23349342d57f9bacd725b8389238bf8abfccddaceb5e579f5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "668cb9e7cc9503c23349342d57f9bacd725b8389238bf8abfccddaceb5e579f5"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "10f406ac516ae0f11a9429c5acbe74f7a6bd339830b4cc427335c282960ebc6b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "10f406ac516ae0f11a9429c5acbe74f7a6bd339830b4cc427335c282960ebc6b"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec/"bin/brighterscript-formatter"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/brighterscript-formatter --version")

    (testpath/"test.bs").write <<~BRIGHTERSCRIPT
      sub Main()
      print "Hello, World!"
      end sub
    BRIGHTERSCRIPT

    system bin/"brighterscript-formatter", "--write", testpath/"test.bs"

    expected_content = <<~BRIGHTERSCRIPT
      sub Main()
          print "Hello, World!"
      end sub
    BRIGHTERSCRIPT

    assert_equal expected_content, (testpath/"test.bs").read
  end
end
