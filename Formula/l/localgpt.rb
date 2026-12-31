class Localgpt < Formula
  desc "Manage 3D world packages and serve them to coding agents over MCP"
  homepage "https://localgpt.app"
  url "https://github.com/localgpt-app/localgpt/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "5555908f6ed7b5dde1dbf2f6e57a8b3e47d1a9eafc18a701f4508adfb381fd96"
  license "Apache-2.0"
  revision 2
  head "https://github.com/localgpt-app/localgpt.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "1aa7217bd5d68dc3081359a0c4fced80e65674592a735943926607b7e34f2ba6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "1d55ffe8bdf2389eacad392a8cf96062a798270be2b2d855cd43fcb02fe1676e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1137694ce0cf5dd528da6ab86394ee0e448404061c12629a7028fdef55f371ff"
    sha256 cellar: :any,                 arm64_linux:   "7e7346f08e786f8efda6fab521dc7fad19a7362b6d7e268dfb45251c4714acf1"
    sha256 cellar: :any,                 x86_64_linux:  "e98b430b2cc83b8cbb38f648ea93b1319093f501b85527cd5081fca77ab963a1"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime"

  on_linux do
    depends_on "libx11"
    depends_on "libxcursor"
    depends_on "libxi"
    depends_on "libxkbcommon"
    depends_on "libxrandr"
    depends_on "mesa"
    depends_on "openssl@4"
    depends_on "wayland"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Link brewed libraries instead of downloading ONNX or vendoring OpenSSL.
    ENV["OPENSSL_NO_VENDOR"] = "1"
    ENV["ORT_LIB_LOCATION"] = formula_opt_lib("onnxruntime")
    ENV["ORT_PREFER_DYNAMIC_LINK"] = "1"
    ENV["ORT_SKIP_DOWNLOAD"] = "1"
    ENV.append "RUSTFLAGS", "-C link-arg=-Wl,-rpath,#{formula_opt_lib("onnxruntime")}"

    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"localgpt", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/localgpt --version")
    system bin/"localgpt", "world", "init", testpath/"example.world"
    assert_match "no history yet", shell_output("#{bin}/localgpt world tips #{testpath}/example.world")
    system bin/"localgpt", "world", "verify", testpath/"example.world"
    assert_match "the batch isn't JSON",
                 shell_output("#{bin}/localgpt world submit #{testpath}/example.world invalid 2>&1", 1)
  end
end
