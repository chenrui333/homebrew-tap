class Putzen < Formula
  desc "Clean build and dependency artifacts"
  homepage "https://github.com/sassman/putzen-rs"
  url "https://github.com/sassman/putzen-rs/archive/refs/tags/v3.3.4.tar.gz"
  sha256 "144a056594ba1fb6b22f45d8dd7f2adb03a1394d74df57a0e45168a7b49d2b72"
  license "GPL-3.0-only"
  head "https://github.com/sassman/putzen-rs.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "ae257e701234432303d1fbc2046c22aae0083383c7fa2dd5dc37fe36c2322752"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "50ce65f60828906c7578c0db97a93284ef42302824b5cdc5a2d46790abc4ac6e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e74c1263ee709bcf6fcf90a2fdbeaa82fd57963f6aed14cd0b8d6003e8054534"
    sha256 cellar: :any,                 arm64_linux:   "810cff8af24d286fb5ba965d9b2bb817e6f6675b1d04b1fa751cd2d632dcd0d5"
    sha256 cellar: :any,                 x86_64_linux:  "6ade8dba972e52e6f5dd2bfbda27731bb0973f112220df5b32dfb966ddedf652"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/putzen --version")
    (testpath/"node_modules/test").write("keep me")
    system bin/"putzen", "--dry-run", "--yes-to-all", testpath
    assert_path_exists testpath/"node_modules/test"
  end
end
