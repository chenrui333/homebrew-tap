class Nanodbc < Formula
  desc "Small C++ wrapper for the native C ODBC API"
  homepage "https://nanodbc.github.io/nanodbc/"
  url "https://github.com/nanodbc/nanodbc/archive/refs/tags/v3.0.9.tar.gz"
  sha256 "8002d1252ab853b75e5c05f6b7f8167684aa507460733f763df0fc0ee51079c6"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "54bbe13ebc559defddaef0475e7b04d2521a6e2e107b2431c80b66ad1b98807f"
    sha256 cellar: :any, arm64_tahoe:   "e1f83f626e4063d5bee5c499d2cb6e273138b78d15a03e0e3c4897f97e074c23"
    sha256 cellar: :any, arm64_sequoia: "02ab75e494571cd809db302fb06923d1a50a8e107972668a76a031c40be76d2e"
    sha256 cellar: :any, arm64_linux:   "01a9b1a7559620bff0c0018af108437f98bbc85831050bd7d73e17abb2a2bc4f"
    sha256 cellar: :any, x86_64_linux:  "e8d307c38dbdf7bebc8f24692ce80f08fd3372e47842a55235afdb63a5a27363"
  end

  depends_on "cmake" => :build

  on_macos do
    depends_on "libiodbc"
  end

  on_linux do
    depends_on "unixodbc"
  end

  deny_network_access!

  def install
    args = %w[
      -DNANODBC_BUILD_EXAMPLES=OFF
      -DNANODBC_BUILD_TESTS=OFF
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~EOS
      #include <nanodbc/nanodbc.h>
      int main() {
        nanodbc::string sql = NANODBC_TEXT("SELECT 1");
        return 0;
      }
    EOS
    system ENV.cxx, "test.cpp", "-std=c++17", "-o", "test", "-I#{include}", "-L#{lib}",
                    "-Wl,-rpath,#{lib}", "-lnanodbc"
    system "./test"
  end
end
