class Toofan < Formula
  desc "Minimal, lightning-fast typing tester TUI"
  homepage "https://github.com/vyrx-dev/toofan"
  url "https://github.com/vyrx-dev/toofan/archive/refs/tags/v2.5.1.tar.gz"
  sha256 "0254c8ca51398ee6fd27e9b6660b942553ce22737f0680be7fc98e63635a0aa1"
  license "MIT"
  head "https://github.com/vyrx-dev/toofan.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "a2af47cf78f811f0dfd622655430537347e67f24e4aa48c3ad4a89973800388c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "91d30ab3ee3df69b6cd9bc474c93ec39f9dec9161a75b91027783551635f4600"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "91d30ab3ee3df69b6cd9bc474c93ec39f9dec9161a75b91027783551635f4600"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f06960fb84689d44361474509788408da31c958e85543a2bd22909e391dd7fc7"
    sha256 cellar: :any,                 x86_64_linux:  "45a5a70dcb72f5e5816ec68511e48b87b6245e283df7b22f589311de828cc1fc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/toofan --version 2>&1")
  end
end
