class Surge < Formula
  desc "Blazing fast TUI download manager"
  homepage "https://github.com/SurgeDM/Surge"
  url "https://github.com/SurgeDM/Surge/archive/refs/tags/v0.13.1.tar.gz"
  sha256 "94e7dba82edd832bdcf3811ccf9d78a4c8f6fdb1a600f96bf2598d70c1bb348e"
  license "MIT"
  head "https://github.com/SurgeDM/Surge.git", branch: "main"

  # Upstream also has browser extension tags such as `ext-v2.1.4`.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "5b0e941249db4fccb2a8054a7225fff9184fccc12b9901dfb00472e5a66833d0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9849ce8ea99f1795c922140af638731c340d8d7505c99106a1c1749e7ff7c526"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "53dd799b744c05033e95d5e069c7a7fe2e93ba767d65b04c44ebe08aeecd46f8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "a9d1d94caac47059b1d30073f53863a5300beaf75879eeafb167cda8dc7142fc"
    sha256 cellar: :any,                 x86_64_linux:  "3dda0a555eef2c39e1644277122c1bf6fed30363fc1d3795b393480ffa68901a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/SurgeDM/Surge/cmd.Version=#{version}
      -X github.com/SurgeDM/Surge/cmd.BuildTime=homebrew
    ]

    system "go", "build", *std_go_args(ldflags:, output: bin/"surge"), "."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/surge --version")

    ENV["XDG_CONFIG_HOME"] = testpath/".config"
    ENV["XDG_STATE_HOME"] = testpath/".local/state"
    ENV["XDG_RUNTIME_DIR"] = testpath/".runtime"

    token = shell_output("#{bin}/surge token").strip
    assert_match(/\A[0-9a-f-]{36}\z/, token)

    assert_path_exists testpath/".local/state/surge/token" if OS.linux?
  end
end
