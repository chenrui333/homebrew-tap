class Herald < Formula
  desc "Terminal email and calendar client"
  homepage "https://github.com/herald-email/herald-mail-app"
  url "https://github.com/herald-email/herald-mail-app/archive/refs/tags/v0.14.0-beta.1.tar.gz"
  sha256 "0c5b4540305656cf156bbb17691d2e1c593d509a1a8025ebda212e12041438ec"
  license "FSL-1.1-ALv2"
  head "https://github.com/herald-email/herald-mail-app.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:-beta\.\d+)?)$/i)
    strategy :github_tags
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "84fa60a21408b4ae349a9035a9c5d6b6ac93f99c948d98b8889e4f45a6a8b624"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "71099a9307326dc633ed5a28193d22faffba77c05aad10d1ebbfdf1e4e2a7a04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e1635953239e8820165621dc17b958b9e634b43af7a63e97e8291aecda262abe"
    sha256 cellar: :any,                 arm64_linux:   "66d0e0e9283dac916940c34c1cac8aa3d4ea3490c29948154f969e2b7195edf2"
    sha256 cellar: :any,                 x86_64_linux:  "29b2a7c973ecc5ef322300e744170ae398b13795a2281b8fc74e93e3b4e8c4dd"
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
