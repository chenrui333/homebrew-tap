class Nino < Formula
  desc "Terminal-based text editor inspired by kilo"
  homepage "https://evanlin96069.github.io/nino-editor/"
  url "https://github.com/evanlin96069/nino/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "628b850ef47631ba1bff48a038700346de1e9a22d4bc082a5bccb57d287947d6"
  license "BSD-2-Clause"
  head "https://github.com/evanlin96069/nino.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "81a96a7aa34f7c0a0932a88976724164fde9aa9a9a18a123862b2d53093907d3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1005af3b2d041b14a1139f9ef40d61403bf6b02c89a16ab7975d393144b11064"
    sha256 cellar: :any,                 arm64_linux:   "6d5309e88d3c5e115c65b65b9efbbd7f089d7ed1dbfd1a45337d4de3221e02a2"
    sha256 cellar: :any,                 x86_64_linux:  "3e389a4926ac68c8da98c4d9bbb65e3d679f4aead06946c6ffb5c055d6283660"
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
