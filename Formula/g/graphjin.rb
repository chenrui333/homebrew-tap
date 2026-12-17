class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.50.tar.gz"
  sha256 "c8afdf2b2ebe95ef932bb21ef082ebec9bc5dafa8b2e273486887e5330a5e151"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "c8355d84fe8b24d14ece9b0a309a8584d01f74ab9edaf392e9a3082a9f27616b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "fc6b2fd158e8a85833783ec0e8a104911836d9e38116093edc7277766966df9b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "59b9ad993c530164d667d3b251c79d114f936a1058ccb78f50eeffa75fc93381"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "99fad88a6d3da8f075b5628b1d7e66cf5f22e80ee03e4b34500843ec8164b2c9"
    sha256 cellar: :any,                 x86_64_linux:  "c3a04f5540e12efd53027f89b5a39e28ffae23f06bce1bb16a50495bf4ebe022"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "cmd" do
      system "go", "mod", "download"
    end
  end

  def install
    ldflags = %W[
      -s -w
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
      -X github.com/dosco/graphjin/serv/v3.version=#{version}
    ]

    cd "cmd" do
      system "go", "build", *std_go_args(ldflags:)
    end

    generate_completions_from_executable(bin/"graphjin", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/graphjin version")

    system bin/"graphjin", "serve", "new", "myapp"
    assert_path_exists testpath/"myapp"
    assert_match "app_name: \"Myapp Development\"", (testpath/"myapp/dev.yml").read
  end
end
