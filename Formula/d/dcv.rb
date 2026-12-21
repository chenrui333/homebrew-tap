class Dcv < Formula
  desc "TUI viewer for docker-compose"
  homepage "https://github.com/tokuhirom/dcv"
  url "https://github.com/tokuhirom/dcv/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "4c9cffa11689bc0f280282d61b70b4aba7eb7f600525c74e71cc4ec8b9f960be"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ee0770ae7af959f57c8e4fb915dd0f0253c0526e38e7f1552122cbca2acd6c35"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b661d44aa9d326eeca7425de23869e7f39fb2bd3e3eb240b8331601bc107604f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b661d44aa9d326eeca7425de23869e7f39fb2bd3e3eb240b8331601bc107604f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "9316cfbcc9507874fbaa572f61d3e51d3523e4d6c66709d7978d1b3776dcc315"
    sha256 cellar: :any,                 x86_64_linux:  "60f2f36bbc6c694dc4fc71e7cb053abdedc30693d6f1203e1a569ef860d80d8b"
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
