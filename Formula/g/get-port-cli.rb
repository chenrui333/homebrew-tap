class GetPortCli < Formula
  desc "Get an available port"
  homepage "https://github.com/sindresorhus/get-port-cli"
  url "https://registry.npmjs.org/get-port-cli/-/get-port-cli-3.0.0.tgz"
  sha256 "42bda9c04261747640267510fdaaeffc6cd712a3c54d675e43dc932cc0a0222f"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4650f2653647628999dc7a68122779c1879e588c14f97b4b7fcd40bbda42ab5b"
    sha256 cellar: :any_skip_relocation, all: "c9833eb3afca770aa416182ba40219741a67b45507a367458781a6fab8d9b262"
  end

  depends_on "node"

  # The test probes for an available port by binding a loopback socket.
  allow_network_access! :test

  def fetch
    system "npm", "install", *std_npm_args(prefix: buildpath/"npm-fetch")
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/get-port --version")

    system bin/"get-port", "--host=127.0.0.1"
  end
end
