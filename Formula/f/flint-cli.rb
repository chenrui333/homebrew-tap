class FlintCli < Formula
  desc "Lightweight tool for managing linux virtual machines"
  homepage "https://pkg.go.dev/github.com/ccheshirecat/flint"
  # The GitHub repository was removed; the Go module proxy still serves the v1.28.0 source
  url "https://proxy.golang.org/github.com/ccheshirecat/flint/@v/v1.28.0.zip"
  sha256 "a413ef9f53c0e611df43c09ee435a093a8a3876042f9ae8111dfe82005fa25ae"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 2
    manifest_sha256 "16465ae36e5608f8b0228fb2d42597c91e62ddf33d6e90164c1f7d7a6a7af9dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "2e460385e7b16e1f458a78a9efd4a8cab02a2788891743d2a16793e6616c35f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9c03351bfc6277d46c713fde7412f609cb51015dca60e636ea83c62a12f2037b"
    sha256 cellar: :any,                 arm64_linux:   "13aa393ac31e3dc02a9fd9b9c7f0ccb87c214a1820b63396c6c307aa818057f1"
    sha256 cellar: :any,                 x86_64_linux:  "d4f945b0b739dc20302b3bfb515495df13a564dbe887a3f9e546a61b92ddd538"
  end

  deprecate! date: "2026-12-28", because: :repo_removed

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "libvirt"
  depends_on "qemu"

  resource "inter-font" do
    url "https://fonts.gstatic.com/s/inter/v20/UcC73FwrK3iLTeHuS_nVMrMxCp50SjIa1ZL7W0Q5nw.woff2"
    sha256 "c940764593d0fe5d596be327ca7558855e018039fb78509aa21921fd3644c3e4"
  end

  deny_network_access!

  def fetch
    cd "ccheshirecat/flint@v#{version}" do
      font_dir = buildpath/"inter-font"
      resource("inter-font").stage font_dir
      font_path = font_dir.children.first
      css = [400, 500, 600, 700].map do |weight|
        <<~CSS
          /* latin */
          @font-face {
            font-family: 'Inter';
            font-style: normal;
            font-weight: #{weight};
            font-display: swap;
            src: url(#{font_path}) format('woff2');
          }
        CSS
      end.join
      (buildpath/"next-font-mock.js").write <<~JS
        module.exports = {
          "https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap": #{css.dump},
        };
      JS

      cd "web" do
        system "npm", "install", *std_npm_args(prefix: false)
      end
      system "go", "mod", "download"
    end
  end

  def install
    # libvirt-go requires cgo; Homebrew enables it by default except on Linux ARM.
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    cd "ccheshirecat/flint@v#{version}" do
      cd "web" do
        system "npm", "install", "--offline", *std_npm_args(prefix: false)
        with_env(NEXT_FONT_GOOGLE_MOCKED_RESPONSES: buildpath/"next-font-mock.js") do
          system "npm", "run", "build"
        end
      end

      system "go", "build", *std_go_args(ldflags: "-s -w", output: bin/"flint")

      generate_completions_from_executable(bin/"flint", shell_parameter_format: :cobra)
    end
  end

  test do
    output = shell_output("#{bin}/flint api-key")
    assert_match "Use this key in the Authorization header", output
  end
end
