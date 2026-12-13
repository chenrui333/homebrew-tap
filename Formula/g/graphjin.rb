class Graphjin < Formula
  desc "Build NodeJS / GO APIs in 5 minutes not weeks"
  homepage "https://graphjin.com/"
  url "https://github.com/dosco/graphjin/archive/refs/tags/v3.28.47.tar.gz"
  sha256 "65ac6f776945581965795fb0ea8d9f63402aff40ccc0ef8c66774bbe854f2742"
  license "Apache-2.0"
  head "https://github.com/dosco/graphjin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4c88308c49e274ef7b57455dead50276d3468506ecc01465608fb5bd40139f1c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b33a4e289c529be62c830edb8b0dd6f9164b5579b56312b092f53788086fec12"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "588ce7fc2694d918ba01adbec3d50029e3cac15de95889c6691d34d543367da7"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "af949dd51b253d2e5a221929ef6b73312db66eb1fad5abd5fdfbb807fbaa68cf"
    sha256 cellar: :any,                 x86_64_linux:  "ff97c274bf76970873ba1585a3b9a2c0d36f7eaa9f0e24cee75ae7b3fdb82ed4"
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
