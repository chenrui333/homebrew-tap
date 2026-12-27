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
    manifest_sha256 "a1d17215ffd9766bcd5b3b449be1cc3dbd4f8370b5716910fb5dfba795c47ab5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "9f2ae87dfd196b3dc23ecda7c7fee5eefc4f366ba7ae884a43f98546efe0248a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ca9a59d701dcdb67564070091fbb940bd93ae64ea4718d77215522b77a46ae21"
    sha256 cellar: :any,                 arm64_linux:   "da131f0abce48bae80b4c29513c623406c7149de7a02efe765d3d929c9fc06e6"
    sha256 cellar: :any,                 x86_64_linux:  "3c95a556ed962c6fb71f41dc1edc97c043a0100ab2151ce33b7de8e6205436c0"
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
