class Bytebox < Formula
  desc "Standalone WebAssembly VM"
  homepage "https://github.com/rdunnington/bytebox"
  url "https://github.com/rdunnington/bytebox/archive/5c8753ba11c394e4d642dddbb459edcd7c97ac26.tar.gz" # for zig 0.15.1
  version "0.0.1"
  sha256 "ed49be2d515765afde9716e9179485b524e9c53989048a9bfb9f416971664846"
  license "MIT"
  revision 1

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    rebuild 1
    manifest_sha256 "b36dbcb5398ab1a788b56fdb204eac97931979d213857c6d6b39410a76d066e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "b0039a23378c81502c0407e1db73cd9acc8700698ad952b5661447c9ef488033"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "52cac1efbb87d4f628ca49bc932cc594d493bd8bdea92341d4faa950edd9d443"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "c24b3d148029cb1b1bcca96960c4b83d802372e742c235c47196dd91ec5308b9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6e2ad7462a4b46b4feda2ced0303894fd01312bcb1b46f0d27eabfd445c6e636"
  end

  depends_on "zig@0.15" => :build
  depends_on "wabt" => :test

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch"
  end

  def install
    system "zig", "build", *std_zig_args(release_mode: :safe)

    # remove non-executables in bin dir
    rm Dir[bin/"*.wasm"] # files are add-one.wasm, mandelbrot.wasm, fibonacci.wasm, memtest.wasm
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bytebox --version")

    (testpath/"test.wat").write <<~EOS
      (module
        (func $test (result i32)
          i32.const 1   ;; push literal 1
          i32.const 2   ;; push literal 2
          i32.add       ;; => 3
        )
        (export "test" (func $test))
      )
    EOS

    # Convert the .wat to .wasm
    system "wat2wasm", "test.wat", "-o", "test.wasm"

    output = shell_output("#{bin}/bytebox test.wasm -i test 2>&1")
    assert_match <<~EOS, output
      return:
        3 (i32)
    EOS
  end
end
