class BrighterscriptFormatter < Formula
  desc "Code formatter for BrighterScript (and BrightScript)"
  homepage "https://github.com/rokucommunity/brighterscript-formatter"
  url "https://registry.npmjs.org/brighterscript-formatter/-/brighterscript-formatter-1.8.5.tgz"
  sha256 "a8759d32a811958ee16b57a836e3f477565b6de5e744dd52fcbff06f1323dd29"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "191115eb366ce4a286db60c767db391b4bec06bd5934d934e3b3890498e6ee86"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "d4d1343acb2a43793a4104c6021e0a58aa3df6d1a6409ba872f4737aea557e64"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d4d1343acb2a43793a4104c6021e0a58aa3df6d1a6409ba872f4737aea557e64"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "feadc9abe2b3bd8307a6164ad3ebe969a498fac1ae1ac5e721643daf9aac771f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "feadc9abe2b3bd8307a6164ad3ebe969a498fac1ae1ac5e721643daf9aac771f"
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
