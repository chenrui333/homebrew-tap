class Sbomgr < Formula
  desc "Grep-like search tool for packages across SPDX and CycloneDX SBOMs"
  homepage "https://github.com/interlynk-io/sbomgr"
  url "https://github.com/interlynk-io/sbomgr/archive/refs/tags/v1.0.3.tar.gz"
  sha256 "6dfc921948b7033675c46fa9248ac2537c73f1e26020ff1d36a5439d9a2e23f9"
  license "Apache-2.0"
  head "https://github.com/interlynk-io/sbomgr.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "02cbae949f7ce895601166162f655c03ab90f5b7423e087b560ea43db1857d14"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "cbf27aa75b7644355d75deb894ec7009b65c6d3c73e236e3ee90a8bcb1c54fb8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cbf27aa75b7644355d75deb894ec7009b65c6d3c73e236e3ee90a8bcb1c54fb8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8bf7fb8dd677ed4b6df0d97d99a3d9f0fcf697855bbb10c0c67dfac20b85e71e"
    sha256 cellar: :any,                 x86_64_linux:  "d93c5ec720b6d8b3e9d67e2a0c29937b75c345c8adaf1e315096993562f4db80"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    revision = build.head? ? Utils.git_short_head : tap.user
    ldflags = %W[
      -X sigs.k8s.io/release-utils/version.gitVersion=#{version}
      -X sigs.k8s.io/release-utils/version.gitCommit=#{revision}
      -X sigs.k8s.io/release-utils/version.gitTreeState=clean
      -X sigs.k8s.io/release-utils/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable bin/"sbomgr", shell_parameter_format: :cobra
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sbomgr version")

    (testpath/"app.cdx.json").write <<~JSON
      {
        "bomFormat": "CycloneDX", "specVersion": "1.4", "components": [
          { "type": "library", "name": "zlib-ng", "version": "2.2.4", "purl": "pkg:generic/zlib-ng@2.2.4" },
          { "type": "library", "name": "zlib", "version": "1.2.11", "purl": "pkg:generic/zlib@1.2.11" }
        ]
      }
    JSON
    (testpath/"app.spdx").write <<~SPDX
      SPDXVersion: SPDX-2.3
      DataLicense: CC0-1.0
      SPDXID: SPDXRef-DOCUMENT
      DocumentName: app
      DocumentNamespace: https://example.com/app
      PackageName: zlib
      SPDXID: SPDXRef-zlib
      PackageVersion: 1.2.11
      ExternalRef: PACKAGE-MANAGER purl pkg:generic/zlib@1.2.11
    SPDX

    %w[app.cdx.json app.spdx].each do |sbom|
      output = shell_output "#{bin}/sbomgr packages --jsonl --output-format=pkgn,pkgv,purl --name=zlib #{sbom}"
      expected = [{ name: "zlib", version: "1.2.11", purl: "pkg:generic/zlib@1.2.11" }]
      assert_equal expected, JSON.parse(output, symbolize_names: true)[:packages]
    end
  end
end
