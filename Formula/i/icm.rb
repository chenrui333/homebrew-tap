class Icm < Formula
  desc "Persistent memory with hybrid search for AI agents"
  homepage "https://github.com/rtk-ai/icm"
  url "https://github.com/rtk-ai/icm/archive/refs/tags/icm-v0.11.6.tar.gz"
  sha256 "23de5bf821352e88aca320657a4d9b0ee3f58d48dedf79e08ac814d8f2a364ee"
  license "Apache-2.0"
  revision 1
  head "https://github.com/rtk-ai/icm.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/chenrui333/tap"
    manifest_sha256 "3268b07c8fea7354ae96f7d1abdff31d2a94cd44332ed50dd6239e9bea19ec1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "57ca79228654a09653fb3c811480ea558ce1e592b1c3b532fd4d98f96bbbb219"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "711c6faa8c315517be6d580467b3befaecbef8d2a689ee127c8697a7858efe0a"
    sha256 cellar: :any,                 arm64_linux:   "be28a37b792508c3e1d87ec8bf9708f4d96e7ae6764c62ed50228752b40a3ff7"
    sha256 cellar: :any,                 x86_64_linux:  "1beaa801b5f562ad0311add72aece06ed1c9db949f05b1e47013e56e946be009"
  end

  depends_on "bun" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "onnxruntime"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    cd "crates/icm-cli/web" do
      system formula_opt_bin("bun")/"bun", "install", "--frozen-lockfile"
    end
  end

  def install
    cd "crates/icm-cli/web" do
      system formula_opt_bin("bun")/"bun", "run", "--bun", "build"
    end

    # Use Homebrew's ONNX Runtime instead of downloading a prebuilt library.
    # Retain every default storage backend, TUI, HTTP API, and the built web UI.
    features = %w[embeddings-dynamic tui http-api backend-sqlite postgres opensearch web]
    system "cargo", "install", *std_cargo_args(path: "crates/icm-cli"),
           "--no-default-features", "--features", features.join(",")
    libexec.install bin/"icm"
    ort_library = formula_opt_lib("onnxruntime")/shared_library("libonnxruntime")
    (bin/"icm").write_env_script libexec/"icm", ORT_DYLIB_PATH: "${ORT_DYLIB_PATH:-#{ort_library}}"
  end

  service do
    run [opt_bin/"icm", "serve", "--http", "127.0.0.1:3000"]
    keep_alive true
    log_path var/"log/icm.log"
    error_log_path var/"log/icm.log"
  end

  test do
    require "json"

    assert_match version.to_s, shell_output("#{bin}/icm --version")
    database = testpath/"memories.db"
    system bin/"icm", "--db", database, "--no-embeddings", "store",
           "--topic", "homebrew", "--content", "Homebrew xenolith fixture memory"
    result = JSON.parse(shell_output("#{bin}/icm --db #{database} --no-embeddings recall xenolith --format json"))
    assert_equal 1, result.length
    assert_match "Homebrew xenolith fixture memory", result.first.to_json
    assert_path_exists database
  end
end
