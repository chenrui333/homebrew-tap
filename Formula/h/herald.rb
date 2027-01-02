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
    manifest_sha256 "0f7d89012ae92df97dd2eae48ea95940f273ad4e66d8063c78ac3fad8f1f823f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "bd33ae84ae7172415e6de582b0fbceb3deab08ab9ad858f00f65ba202d5eba01"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b2585310ae5b807d6b5c147ae9553541a90d86fe65ff4a95f12974b5d3cf05ba"
    sha256 cellar: :any,                 arm64_linux:   "a9d42daf0f3703d61918e5ee861788c10d2213f5eea2213f88112e0ce354e0b0"
    sha256 cellar: :any,                 x86_64_linux:  "f0c13b57b7e80be335993e40e07543d3b7f5afa64b0f5d7a0d7716a579fddd20"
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

      An unencrypted copy of the old cache can remain in
      ~/.herald/*.migration/cache-*.db. Once herald works, you can delete it;
      `herald migrate --rollback` then no longer works.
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
