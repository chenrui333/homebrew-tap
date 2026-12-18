class Trdl < Formula
  desc "Deliver software updates securely from a trusted TUF repository"
  homepage "https://trdl.dev/"
  url "https://github.com/werf/trdl/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "78f48ca68c923c8862affac282ed392beb18426aabc5366c214e336092d28756"
  license "Apache-2.0"
  head "https://github.com/werf/trdl.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1924f0ae30c79ced96fe207f7663bbaa3e295ecf0332661387efb2febfebba9d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "67e49db708c0a4b1e66d39496513a683de073ecbcc59479e72da1a525d8b15d6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "67e49db708c0a4b1e66d39496513a683de073ecbcc59479e72da1a525d8b15d6"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "0da7bcb933644e99714b8d489a6e5e830462eca5be6472c3e2e7cca1f39f3088"
    sha256 cellar: :any,                 x86_64_linux:  "9966df05df1140da7b2bed22c578c45c1fd50fc6748a9df1db44eacfb6488521"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "client" do
      system "go", "mod", "download"
    end
  end

  def install
    ldflags = "-X github.com/werf/trdl/client/pkg/trdl.Version=#{version}"
    cd "client" do
      system "go", "build", *std_go_args(ldflags:), "./cmd/trdl"
    end
  end

  test do
    ENV["TRDL_DEBUG"] = "true"
    ENV["TRDL_HOME_DIR"] = testpath.to_s

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output = shell_output("#{bin}/trdl list")
    assert_match "Name", output
    assert_match "Default Channel", output
  end
end
