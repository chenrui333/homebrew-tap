class Cooldeck < Formula
  desc "Keyboard-driven terminal dashboard for Coolify"
  homepage "https://github.com/Resetnak/cooldeck"
  url "https://github.com/Resetnak/cooldeck/archive/refs/tags/v0.6.2.tar.gz"
  sha256 "84a2a43f8b7e5e12814abcd9213c681f15d1f3ac16d2a1bd25f4901e3a4dfeb7"
  license "MIT"
  head "https://github.com/Resetnak/cooldeck.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "77379c3639d3d6108bd21766866c4780fb14e5c1f3222fad25a5910a2b9649af"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "59d0afb2e192f6bcb5f44d1b0d8a2679d2dc83c323f26884169fec73d4a950bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "59d0afb2e192f6bcb5f44d1b0d8a2679d2dc83c323f26884169fec73d4a950bf"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f4f5e73262bc91e914e63cc86888c621f874b82d0f179811d52983334901c1a3"
    sha256 cellar: :any,                 x86_64_linux:  "852e15a64f21860619125b9b071050e2d56b097edbfcc83195a215603a94d301"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/resetnak/cooldeck/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/cooldeck"
    generate_completions_from_executable(bin/"cooldeck", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cooldeck version")
    output = shell_output("#{bin}/cooldeck --config #{testpath}/missing.toml config validate 2>&1", 1)
    assert_match "configuration file not found", output
  end
end
