class Sbommv < Formula
  desc "Transfers SBOMs between folders, GitHub, S3, Dependency-Track and Interlynk"
  homepage "https://github.com/interlynk-io/sbommv"
  url "https://github.com/interlynk-io/sbommv/archive/refs/tags/v1.0.3.tar.gz"
  sha256 "2023dc1b0b8db6259ad59d4be63bcfbef5172bcb682c39ea98863c9bcfe72dd5"
  license "Apache-2.0"
  head "https://github.com/interlynk-io/sbommv.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3992d27d107653d7e691e651127c334fec58b4db9c45e654980ae619c9fe8af0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "be47aec64863196242eef3dad5bf74cbcd76ca3f53b368bc82f78a54da1e10a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "be47aec64863196242eef3dad5bf74cbcd76ca3f53b368bc82f78a54da1e10a4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "4344a047d3c041bd43454840d054e9e3cee9af431803cb47b236d40081f857e6"
    sha256 cellar: :any,                 x86_64_linux:  "a18ea56798523f0d9104e79e6c6ed5bd3e34f21429cb36d7997dfcc00b8b5e5f"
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

    generate_completions_from_executable bin/"sbommv", shell_parameter_format: :cobra
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sbommv version")

    (testpath/"in").mkpath
    (testpath/"in/app.cdx.json").write <<~JSON
      {
        "bomFormat": "CycloneDX",
        "specVersion": "1.4",
        "components": [
          { "type": "library", "name": "zlib", "version": "1.2.11" }
        ]
      }
    JSON
    (testpath/"in/config.json").write '{ "name": "not-an-sbom" }'

    system bin/"sbommv", "transfer", "--input-adapter=folder", "--in-folder-path=in",
                                     "--output-adapter=folder", "--out-folder-path=out"
    assert_equal (testpath/"in/app.cdx.json").read, (testpath/"out/app.cdx.json").read
    refute_path_exists testpath/"out/config.json" # not an SBOM, hence not moved
  end
end
