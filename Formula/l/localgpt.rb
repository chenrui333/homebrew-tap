class Localgpt < Formula
  desc "Local AI assistant with persistent memory, autonomous tasks, and semantic search"
  homepage "https://localgpt.app"
  url "https://github.com/localgpt-app/localgpt/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "5555908f6ed7b5dde1dbf2f6e57a8b3e47d1a9eafc18a701f4508adfb381fd96"
  license "Apache-2.0"
  revision 1
  head "https://github.com/localgpt-app/localgpt.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "905898404a04227324deaccb3a6b79105e35fbdd4e2f8b1646e37a19450107b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4fea984a3de9c58ba6b2b296eb459819ca5d726d8a2e0d47c475478b75f98e37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0f0205e1b607b5fabdcc7bc6be272a6234afb0b2ac34f1058e4d3c09760fab79"
    sha256 cellar: :any,                 arm64_linux:   "7bedad4ddfcb14ba238740a95354cef8a3c27b0901f38115896c027800d5b0c2"
    sha256 cellar: :any,                 x86_64_linux:  "14b8657186c1a453e03dc9b0e4e7be3b1176a796b1e673fcbed0b7a94e1ef8bb"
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

  service do
    run [opt_bin/"localgpt", "daemon", "start", "--foreground"]
    keep_alive true
    log_path var/"log/localgpt.log"
    error_log_path var/"log/localgpt.log"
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
