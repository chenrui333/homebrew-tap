class Herald < Formula
  desc "Terminal email and calendar client"
  homepage "https://github.com/herald-email/herald-mail-app"
  url "https://github.com/herald-email/herald-mail-app/archive/refs/tags/v0.13.0-beta.1.tar.gz"
  sha256 "375b14515dc66b423ebe6ac580fc561e7285b7ac11bf42c9d3d69e576796ed39"
  license "FSL-1.1-ALv2"
  head "https://github.com/herald-email/herald-mail-app.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-beta\.\d+)?)$/i)
    strategy :github_tags
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "6f26b400e5042cab2847d57d958c344c79edb236ee7bb0d6b3154bd94153e3c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "3f351c7b339b9010de0b9bee5e2e730e31d0b0412cf5e1924a9d6a367c100c04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "d2118f4bd83be5f5e18c37ad9f7cdec4e2f5b5c25452e2c5c554c613776ce758"
    sha256 cellar: :any,                 arm64_linux:   "f1c8a552f4e40e01a569e0dcd8368f4f703946d8d4d65238f3e7f9592ee755b4"
    sha256 cellar: :any,                 x86_64_linux:  "ad0100ce0394e9e39eb10d4f2fef7d542f77f8c937cea370c331ce1105c00bce"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # go-sqlite3 requires cgo on every supported platform.
    ENV["CGO_ENABLED"] = "1"
    ldflags = "-X github.com/herald-email/herald-mail-app/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/herald"
  end

  service do
    run [opt_bin/"herald", "serve"]
    log_path var/"log/herald.log"
    error_log_path var/"log/herald.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/herald --version")
    output = shell_output("#{bin}/herald serve --config #{testpath}/missing.yaml 2>&1", 1)
    assert_match "Failed to load config", output
  end
end
