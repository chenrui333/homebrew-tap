class Sbomit < Formula
  desc "Generates SBOMs from in-toto Witness attestations"
  homepage "https://github.com/SBOMit/sbomit"
  url "https://github.com/SBOMit/sbomit/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "df8fc91bf0144bd675a2791b5be0b9da4dbac57e9a860ae63c93ca2a6c11a680"
  license "Apache-2.0"
  head "https://github.com/SBOMit/sbomit.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "db16c339e321355e679969a50f5b0343f30448b5c74ffac2be9d2b468d4d72a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1778393d59f098d651da42ceab5d530c9af685b149a1b1d055b259f5f78f42a9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1778393d59f098d651da42ceab5d530c9af685b149a1b1d055b259f5f78f42a9"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "b9b6b57719212f9b950ad27aa3e156b00f3534a39a76c7ea3205bdbcdf2bc8de"
    sha256 cellar: :any,                 x86_64_linux:  "0abaa397ba7181adb666562fde6419c272c43349412127c4c4e53f56ee6eabdb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable bin/"sbomit", shell_parameter_format: :cobra
  end

  test do
    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.

    (testpath/"attestation.json").write <<~JSON
      {
        "_type": "https://in-toto.io/Statement/v0.1",
        "predicateType": "https://witness.testifysec.com/attestation-collection/v0.1",
        "predicate": {
          "name": "build",
          "attestations": [
            {
              "type": "https://witness.dev/attestations/material/v0.1",
              "attestation": {
                "/go/pkg/mod/github.com/spf13/cobra@v1.8.0/command.go": { "sha256": "#{"a" * 64}" },
                "main.go": { "sha256": "#{"b" * 64}" }
              }
            }
          ]
        }
      }
    JSON

    cyclonedx = JSON.parse shell_output("#{bin}/sbomit generate --format=cdx15 attestation.json")
    expected_components = {
      "github.com/spf13/cobra" => "pkg:golang/github.com/spf13/cobra@v1.8.0",
      "main.go"                => nil,
    }
    assert_equal expected_components, cyclonedx["components"].to_h { |component| component.values_at("name", "purl") }

    spdx = JSON.parse shell_output("#{bin}/sbomit generate attestation.json")
    assert_equal ["main.go"], spdx["files"].map { |file| file["fileName"] }
  end
end
