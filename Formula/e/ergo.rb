class Ergo < Formula
  desc "Modern IRC server (daemon/ircd) written in Go"
  homepage "https://github.com/ergochat/ergo"
  url "https://github.com/ergochat/ergo/archive/refs/tags/v2.19.3.tar.gz"
  sha256 "bbefa860403645c2f47c56f4155d20778191fb0a25e15a5d576c2361707d5c6d"
  license "MIT"
  head "https://github.com/ergochat/ergo.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "0918e4b36da6d3e723f60762783525b5da22dbff65f364f36dd39db53aa4ee1a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "71f3ff7f04476727bb4f6fce611a6cf405f53535d6198b82371627df9c796722"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "71f3ff7f04476727bb4f6fce611a6cf405f53535d6198b82371627df9c796722"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "3b5067c3407be893d3a2dfdd3d6dbaf95a881e318453135bcec5044d4788a5f6"
    sha256 cellar: :any,                 x86_64_linux:  "6adda0c49b64b1b4f33d5e9039e7df918c1d26d3748c83eda0a250f87a899f23"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ergo --version")

    output = shell_output("#{bin}/ergo defaultconfig")
    assert_match "# This is the default config file for Ergo", output
  end
end
