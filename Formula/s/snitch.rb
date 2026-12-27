class Snitch < Formula
  desc "SNI-based host discovery tool for TLS layer reconnaissance"
  homepage "https://github.com/cirosec/SNItch"
  url "https://github.com/cirosec/SNItch/archive/refs/tags/v1.4.1.tar.gz"
  sha256 "00949acd7577a7e72001feb4342ffbf2e29e2cdeb625524a77d53d94ba823145"
  license "AGPL-3.0-only"
  head "https://github.com/cirosec/SNItch.git", branch: "main"

  # Upstream also has tags with a suffix such as `v1.4-public`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "02da3de0d4d138612015f4f612baa44de39ebd9a78f5121117b47a0958f95e94"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "75ce72d32c184886e1b139d899c6f7c06ad5cfb3700dac768f6db6c3daf32202"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "75ce72d32c184886e1b139d899c6f7c06ad5cfb3700dac768f6db6c3daf32202"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f88126ba16e50776cf63c2343b448ba3e058278ebe686dc757a6a89589741afb"
    sha256 cellar: :any,                 x86_64_linux:  "87450aea8ea3e9bad3e598fc9a0a324705c14f467460c4e4388281840f9419ae"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["GOTOOLCHAIN"] = "local"

    system "go", "build", *std_go_args(ldflags: "-X main.VERSION=#{version}")
    generate_completions_from_executable(bin/"snitch", shell_parameter_format: :cobra)
  end

  test do
    assert_match "SNItch version #{version}", shell_output("#{bin}/snitch --version")

    output = shell_output(bin/"snitch")
    assert_match "No targets or hosts found.", output
    assert_match "Provide targets as positional argument", output
  end
end
