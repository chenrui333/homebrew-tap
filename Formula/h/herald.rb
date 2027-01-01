class Herald < Formula
  desc "Terminal email and calendar client"
  homepage "https://github.com/herald-email/herald-mail-app"
  url "https://github.com/herald-email/herald-mail-app/archive/refs/tags/v0.17.0-beta.1.tar.gz"
  sha256 "1a8fdeb05a8b562c7ed5df13f385b0cb5a3f6ec404706fe426a7f94feb871493"
  # BSD-3-Clause covers the bundled SQLCipher.
  license all_of: ["FSL-1.1-ALv2", "BSD-3-Clause"]
  head "https://github.com/herald-email/herald-mail-app.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-beta\.\d+)?)$/i)
    strategy :github_tags
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "d6603738a9d812c6391fb18172dae60efc06b9afe3605be48476232305a30774"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a05c3e0a10a6f9c804081cc1c7fd90e69922f65c504e2247de83fd5d6a73be10"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2ac7337ab38b27beec6f40e6801a7d790b744aa76cfcab2a666741b1f78b1ae0"
    sha256 cellar: :any,                 arm64_linux:   "f530a00629ba07fc6e8e239c0ba95096d48b72e25639426519ac7f620db42595"
    sha256 cellar: :any,                 x86_64_linux:  "15c745b566d01d06027644e7dd7f9c5339ec0909da35abdf7ba53d6f97848d06"
  end

  depends_on "go" => :build

  # The bundled SQLCipher uses CommonCrypto on macOS.
  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # go-sqlite3 requires cgo on every supported platform.
    ENV["CGO_ENABLED"] = "1"
    ldflags = "-X github.com/herald-email/herald-mail-app/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/herald"
    doc.install "third_party/go-sqlite3/SQLCIPHER_LICENSE.md" => "LICENSE.sqlcipher",
                "third_party/go-sqlite3/LICENSE"              => "LICENSE.go-sqlite3"
  end

  def caveats
    <<~EOS
      Since 0.17, the first start encrypts an existing mail cache. Before that, stop
      herald (also `brew services stop herald`) and back up ~/.herald.

      The key is in the system's credential store, or comes from HERALD_TOKEN_STORE_KEY
      if that is set. Without either, as on many headless Linux systems, herald does
      not start. The service and the terminal client must use the same one; the service
      does not see variables set in your shell.

      If the key is lost, the local mail cache and memory data cannot be read.
    EOS
  end

  service do
    run [opt_bin/"herald", "serve"]
    log_path var/"log/herald.log"
    error_log_path var/"log/herald.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/herald --version")
    output = shell_output("#{bin}/herald serve --config #{testpath}/missing.yaml 2>&1", 1)
    assert_match "Failed to load config", output
  end
end
