class Layerx < Formula
  desc "Inspect Docker image layers"
  homepage "https://github.com/deveshctl/layerx"
  url "https://github.com/deveshctl/layerx/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "f5e4589ae22edcda574890a791f82e0e8a967d47ec4f575fa5f33a02c8e28c1f"
  license "MIT"
  head "https://github.com/deveshctl/layerx.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5a0d7e3e09a65f57ad57e21107bb7f95cb7cfeaf2c64db8c009f928216a9a324"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "957f4b374827e862050d71b88917a27fd03a55f51d7c6deb8a77ef47cb11a7c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "957f4b374827e862050d71b88917a27fd03a55f51d7c6deb8a77ef47cb11a7c7"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "517f0cc4f10c1a6d9996f7ea69d96fc30ac4026b2b6d547972c7eb84e3a38fe3"
    sha256 cellar: :any,                 x86_64_linux:  "0df935359cecbf621c8e6b33deb0b449b77687e39e4848fe197dd13a15d84f87"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"layerx", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/layerx --version")
    output = shell_output("#{bin}/layerx --engine invalid example 2>&1", 2)
    assert_match 'invalid engine "invalid"', output
  end
end
