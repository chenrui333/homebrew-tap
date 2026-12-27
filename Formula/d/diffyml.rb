class Diffyml < Formula
  desc "Structural YAML diff tool with Kubernetes intelligence"
  homepage "https://github.com/szhekpisov/diffyml"
  url "https://github.com/szhekpisov/diffyml/archive/refs/tags/v1.8.5.tar.gz"
  sha256 "df8f0f734642de5b7c2d282a6ff89c5c7c02f606d7f1b913eb7f4eb3063aa3f6"
  license "MIT"
  head "https://github.com/szhekpisov/diffyml.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "19d33be26792d646eac416e1279be1080cc0f20f29edf9ee8878ea8c5690bf76"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "a490099493fac87c3c5fe1e9458226582f05b240ced8c835af4a4ddb77fe9d64"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a490099493fac87c3c5fe1e9458226582f05b240ced8c835af4a4ddb77fe9d64"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "1efd54878e7c19a09d32924b1d986ef40113fe31932c459469e5abc5444cfcea"
    sha256 cellar: :any,                 x86_64_linux:  "44f6c3077fda79913e7982b4638ee3e2972c501fbb961a996756cb8e74799705"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.buildDate=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/diffyml --version")

    (testpath/"from.yml").write "name: old\n"
    (testpath/"to.yml").write "name: new\n"
    output = shell_output("#{bin}/diffyml --color never from.yml to.yml")
    assert_match "Found one difference", output
    assert_match "+ new", output
  end
end
