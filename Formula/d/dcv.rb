class Dcv < Formula
  desc "TUI viewer for docker-compose"
  homepage "https://github.com/tokuhirom/dcv"
  url "https://github.com/tokuhirom/dcv/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "4c9cffa11689bc0f280282d61b70b4aba7eb7f600525c74e71cc4ec8b9f960be"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "be1d34bf0106a92f7ced9ef870090f0cac1f9ac22ba2ef88aa3dca0e719873d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8c7894ee4d6245d134add0edae4dd6455a979a7ae544ed6d47a1c16d24b60153"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8c7894ee4d6245d134add0edae4dd6455a979a7ae544ed6d47a1c16d24b60153"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "34cf33f3ad0fdcb12b512d28b39bb1b5324cdb65980349e355bad7649f014d44"
    sha256 cellar: :any,                 x86_64_linux:  "1f129a4644382e2a0d78abc3863f88e49da4fd4742749cb71b9aa9c40d910bc9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build-helpers"

    ldflags = "-s -w"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    require "open3"

    # FIXME: Upstream does not expose a version command; replace this with a version assertion when available.
    output, status = Open3.capture2e(bin/"dcv", "--not-a-real-option")
    refute_predicate status, :success?
    assert_match "not-a-real-option", output
  end
end
