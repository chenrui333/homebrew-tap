class Moltis < Formula
  desc "Local-first personal AI gateway with plugin-driven channels"
  homepage "https://moltis.org/"
  url "https://github.com/moltis-org/moltis/archive/refs/tags/20261023.01.tar.gz"
  sha256 "0735283bf2b15613f5733e613fae80ffd1113833bb98c3357c2e3570fb87d703"
  license "MIT"
  head "https://github.com/moltis-org/moltis.git", branch: "main"

  # Upstream also has tags whose release failed, such as `20261211.01`.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "4c73263fed0d09df9fff8dda235cfb9c9a3a28de06b25f2a99fd26f9e0fca165"
    sha256               arm64_tahoe:   "b979407102c4fcfb30fb087409d29234226e633ce961c9c479b555f04aaf8bd6"
    sha256               arm64_sequoia: "59377b4cd270dc9e481437091d0de14e9b359a6e67a0fc70a992cefd5fdea71c"
    sha256 cellar: :any, arm64_linux:   "d8d10a48aa27dd8461db202c79e3441c592e66e28ee9a0568c51b6f3637689c6"
    sha256 cellar: :any, x86_64_linux:  "b977a613f57be5ed5c9de02b986831b9da05fcd432a463d7c4e7a088f788e114"
  end

  depends_on "cmake" => :build
  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "llvm" => :build
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    cd "crates/web/ui" do
      system "npm", "ci", "--ignore-scripts"
    end
  end

  def install
    ENV["MOLTIS_VERSION"] = version.to_s
    ENV["OPENSSL_NO_VENDOR"] = "1"
    ENV["RUSTC_BOOTSTRAP"] = "1"
    # Avoid compiling embedded WASM tools on unsupported build targets.
    inreplace "Cargo.toml",
      %r{^(moltis-tools += )\{ path = "crates/tools" \}$},
      '\1{ default-features = false, path = "crates/tools" }'

    if OS.linux?
      zlib = Formula["zlib-ng-compat"]
      ENV["LIBCLANG_PATH"] = formula_opt_lib("llvm").to_s
      ENV["ZLIB_ROOT"] = zlib.opt_prefix.to_s
      ENV.append_path "PKG_CONFIG_PATH", zlib.opt_lib/"pkgconfig"
      ENV.append "LDFLAGS", "-L#{zlib.opt_lib}"
      ENV.append "CPPFLAGS", "-I#{zlib.opt_include}"
    end

    system "./scripts/build-web-assets.sh"
    system "cargo", "install", "--no-default-features", "--features", "lightweight,embedded-assets",
      *std_cargo_args(path: "crates/cli")
  end

  service do
    run [opt_bin/"moltis", "gateway"]
    keep_alive true
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/moltis --version")
    assert_match "No issues found.", shell_output("#{bin}/moltis config check 2>&1")
  end
end
