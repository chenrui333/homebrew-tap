class Cnspec < Formula
  desc "Open source, cloud-native security and policy project"
  homepage "https://github.com/mondoohq/cnspec"
  url "https://github.com/mondoohq/cnspec/archive/refs/tags/v14.19.0.tar.gz"
  sha256 "d73eabbbd74a1b645e1a3b490cce53ea0bc58a7f4c5cddcfe8e9d3622fc3c97f"
  license "BUSL-1.1"
  head "https://github.com/mondoohq/cnspec.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0c93d4a8424ec56cb472d57f0fcc31c3bd46468d3f7ce0517d1095863c1e5f55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e812f15d2a9a960e0f06cda6bf434c51d908c29b5464d5d7ef6db6bfe974affc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "28e1194477a6ba5becd1d57c8aae1d91d9ef3b4c39c37ed4bb74529af1a0511f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "042061a7dd23309c8bfae24c6f5cf80d9229e75ceb8ca302869c68443093bd83"
    sha256 cellar: :any,                 x86_64_linux:  "00bb60c6e73cbbf64754e04d3498c2619079c1b6c119168e1a8748876dc80818"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X go.mondoo.com/cnspec.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./apps/cnspec"

    generate_completions_from_executable(bin/"cnspec", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cnspec --auto-update=false version")

    output = shell_output("#{bin}/cnspec --auto-update=false policy list 2>&1", 1)
    assert_match "Error: cnspec has no credentials. Log in with `cnspec login`", output
  end
end
