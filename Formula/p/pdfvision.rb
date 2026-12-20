class Pdfvision < Formula
  desc "Extract text, metadata, layout, and images from PDFs for AI agents"
  homepage "https://pdfvision.dev/"
  url "https://registry.npmjs.org/pdfvision/-/pdfvision-0.19.0.tgz"
  sha256 "ab64cbf26b7ede648559afaf3e5bc8261df268da5892715a18dfc79b0d68c19e"
  license "MIT"
  head "https://github.com/yamadashy/pdfvision.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "f99aade791810418ff1df75c845097b3ee46dc29c9fd557bd4ea7dfe40993bb9"
    sha256 cellar: :any,                 arm64_tahoe:   "1dc5f6735dec065ef102f2dd8e53c02e6d1977435053ced19c79f2fd448a93f0"
    sha256 cellar: :any,                 arm64_sequoia: "1dc5f6735dec065ef102f2dd8e53c02e6d1977435053ced19c79f2fd448a93f0"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "28db292eaa87bbcf592902a38aaf84c1cb10984a6cd40941303533d2896e272c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "74f4c325eaf75648b20405f117ce784fa56360a84e774cfb296636ba6fe60a8e"
  end

  depends_on "node"

  deny_network_access!

  def prepare_package_json
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.delete("devDependencies")
    (buildpath/"package.json").atomic_write(JSON.pretty_generate(package_json))
  end

  def fetch
    prepare_package_json
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    prepare_package_json
    rm_r buildpath/"npm-fetch" if (buildpath/"npm-fetch").exist?
    system "npm", "install", "--offline", *std_npm_args

    node_modules = libexec/"lib/node_modules/pdfvision/node_modules"
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    native = "#{os}-#{arch}"
    native += "-gnu" if OS.linux?
    node_modules.glob("**/@napi-rs/canvas-*").each do |dir|
      rm_r(dir) if dir.basename.to_s != "canvas-#{native}"
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pdfvision --version")

    cp test_fixtures("test.pdf"), testpath/"test.pdf"
    output = shell_output("#{bin}/pdfvision test.pdf --json --no-cache --render --render-output #{testpath}/images")
    document = JSON.parse(output)
    assert_equal 1, document.fetch("totalPages")
    assert_match "Homebrew test", document.fetch("pages").fetch(0).fetch("text")
    assert_path_exists testpath/"images/page-1.png"

    (testpath/"invalid.pdf").write "not a PDF document"
    assert_match "Invalid PDF", shell_output("#{bin}/pdfvision invalid.pdf --no-cache 2>&1", 1)
  end
end
