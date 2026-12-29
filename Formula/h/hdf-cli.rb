class HdfCli < Formula
  desc "Validate, query and convert Heimdall Data Format security results"
  homepage "https://mitre.github.io/hdf-libs/docs/packages/hdf-cli.html"
  url "https://github.com/mitre/hdf-libs/archive/refs/tags/v3.9.0.tar.gz"
  sha256 "656d9f256b07c7083ae18640050c91f64f4fe6dc690f6b95688f84881fbff7d5"
  license "Apache-2.0"
  head "https://github.com/mitre/hdf-libs.git", branch: "main"

  # Upstream also tags nightly snapshots such as `hdf-cli/v3.9.0-next.48329022454.1`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6d6ec9112ee4244ab35888ba0630e26fb2aafcdafa79bdef598db25f3c2d02f4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e5d591da5e027ff2c47bcc44ba9c26623ba81f37d7a74a476f6bdf3de3cd3410"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0e786665ff6c0d91858ea53e98812c9f4a6fd88887a7019b4e48922fe7341320"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "8cc5dfb45de40e8a6cb7012f9561cb27e10b5b3c76d083867f539b0e0c39b343"
    sha256 cellar: :any,                 x86_64_linux:  "42dc94fd4765beaa07fb9986cfe585a25028754159b72e140ef321645a8b9250"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "hdf-cli" do
      system "go", "mod", "download"
    end
  end

  def install
    revision = build.head? ? Utils.git_short_head : tap.user
    ldflags = %W[
      -X github.com/mitre/hdf-libs/hdf-cli/v3/cmd/hdf/cmd.version=#{version}
      -X github.com/mitre/hdf-libs/hdf-cli/v3/cmd/hdf/cmd.commit=#{revision}
      -X github.com/mitre/hdf-libs/hdf-cli/v3/cmd/hdf/cmd.date=#{time.iso8601}
    ]
    cd "hdf-cli" do
      system "go", "build", *std_go_args(ldflags:, output: bin/"hdf"), "./cmd/hdf"
    end

    generate_completions_from_executable bin/"hdf", shell_parameter_format: :cobra
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hdf version")

    (testpath/"gosec.json").write <<~JSON
      {
        "Issues": [
          {
            "rule_id": "G304",
            "severity": "MEDIUM",
            "details": "Potential file inclusion via variable"
          }
        ]
      }
    JSON

    system bin/"hdf", "convert", "--from=gosec", "gosec.json", "--output=hdf.json"
    assert_match "is a valid HDF results file", shell_output("#{bin}/hdf validate hdf.json")
    assert_match(/G304\s+failed\s+MED\s+Potential file inclusion via variable/,
                 shell_output("#{bin}/hdf query hdf.json"))
  end
end
