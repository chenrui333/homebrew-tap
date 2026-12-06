class Ck < Formula
  desc "Local semantic and hybrid BM25 grep for code and text"
  homepage "https://github.com/BeaconBay/ck"
  url "https://github.com/BeaconBay/ck/archive/refs/tags/0.8.1.tar.gz"
  sha256 "69678a5c6e619693ec0fa1743acb42e1ec2b3365487cf918c800ed2f6b2cac2a"
  license any_of: ["MIT", "Apache-2.0"]
  revision 1
  head "https://github.com/BeaconBay/ck.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3bfb88b45255203a90978ed70d134e57e1761f5a98bfe5406cf42cde660f5eec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "7e8dbf52bac7e6112911d5cf585210972a5e5e2c3dac866018857f9865c6c599"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "738d87510dd6165d5b58bc4e5d1d34051f65ec705b5c6195378786f2ffb3bf5b"
    sha256 cellar: :any,                 arm64_linux:   "2f62fac3cad23807c30906fac0f07bfafd8c171d44195a44076dbb4821baf732"
    sha256 cellar: :any,                 x86_64_linux:  "fb4e28c0507cb6104c385edb132edfde30bb9435ee58b3dde77b160d56ae42d4"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime"

  on_linux do
    depends_on "openssl@4" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Link the packaged native library rather than downloading an ONNX Runtime binary.
    ENV["ORT_LIB_LOCATION"] = formula_opt_lib("onnxruntime")
    ENV["ORT_PREFER_DYNAMIC_LINK"] = "1"
    ENV["ORT_SKIP_DOWNLOAD"] = "1"
    ENV.append "RUSTFLAGS", "-C link-arg=-Wl,-rpath,#{formula_opt_lib("onnxruntime")}"
    system "cargo", "install", *std_cargo_args(path: "ck-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ck --version")

    (testpath/"example.txt").write "first line\nhomebrew-semantic-fixture\nlast line\n"
    output = shell_output("#{bin}/ck -n homebrew-semantic-fixture example.txt")
    assert_match "2:homebrew-semantic-fixture", output
  end
end
