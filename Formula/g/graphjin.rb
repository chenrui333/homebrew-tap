class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.52.tar.gz"
  sha256 "cda2d2ce390794e47d129ddcaf4203469420261ccf3346ffb64a7bb13c4995a1"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "b968f2528b85a19a3ceb0458482c388f76da342df095a49a1707cb2b52cb5225"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "5a45a8c1e9baf8505ff88743903fb44e7de335de062a5b1a0aff3f633af9a3a2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ff6baa88d2e6662d1ca7184e31b60ffcb7878843c89d319d07816c7ca2bc9178"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "64a707ad3e01aa33b35158ca41f564482fa0e0bad85b14fc37bacb5c202ef5d4"
    sha256 cellar: :any,                 x86_64_linux:  "26ef384fb1792e0ea37cca7691e5e568684a7d9cbd236e8d7389d3d086e6586e"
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
