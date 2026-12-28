class UnusedDeps < Formula
  desc "Determine any unused dependencies in java_library rules"
  homepage "https://github.com/bazel-contrib/buildtools"
  url "https://github.com/bazel-contrib/buildtools/archive/refs/tags/v10.3.0.tar.gz"
  sha256 "702c430e765721c7936e60904bbd61d66a1830940caefc03b8f0df08281a50f1"
  license "Apache-2.0"
  head "https://github.com/bazel-contrib/buildtools.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a3484f5d1ed57966c7009951e4275e08a7af6aea7962d46df7c4e9cbf10a80e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "65412a211ab4195d21c96c778408b4090f7d80d3de165202aafa63896e397b75"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "65412a211ab4195d21c96c778408b4090f7d80d3de165202aafa63896e397b75"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9efce4bd55d58f04ef6a91b922bf3db9bc5951e7200afacc8db45063c195fd71"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "fb3f5e892deca261177fe1879c2b66b9ac7d3d891c00b342f95887d0fc2128ba"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.buildVersion=#{version}", output: bin/"unused_deps"), "./unused_deps"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/unused_deps --version")

    (testpath/"bin").mkpath
    output = with_env(PATH: (testpath/"bin").to_s) do
      shell_output("#{bin}/unused_deps 2>&1", 2)
    end
    assert_match "executable file not found", output
  end
end
