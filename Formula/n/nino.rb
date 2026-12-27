class Nino < Formula
  desc "Terminal-based text editor inspired by kilo"
  homepage "https://evanlin96069.github.io/nino-editor/"
  url "https://github.com/evanlin96069/nino/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "628b850ef47631ba1bff48a038700346de1e9a22d4bc082a5bccb57d287947d6"
  license "BSD-2-Clause"
  head "https://github.com/evanlin96069/nino.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "9bb94c2fbc929043f6fe1f02db774d40fcad9242d3bbf5f83396301de6ae9e2f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "219e3a3ec88d377ebf4b56cd2217b60e93130dff23b33ff7469b743c4e9e7c91"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f86b156db4702a2ee9c26712f4b795cad3d92bea4f5254f7f2d9cd80644e4061"
    sha256 cellar: :any,                 arm64_linux:   "2a1947e7d829326d226b680c84971967943913d78cbe07afaf7d73109e057090"
    sha256 cellar: :any,                 x86_64_linux:  "833ba8c1b6136f405e6f41d762b1bc974cee134eaec0b585c03df16a8847f164"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    require "pty"

    # nino opens /dev/tty before it reads its options.
    output = +""
    PTY.spawn("#{bin}/nino", "-v") do |r, _w, _pid|
      loop { output << r.readpartial(4096) }
    rescue EOFError, Errno::EIO
      nil
    end
    assert_match "Exe version #{version}", output
  end
end
